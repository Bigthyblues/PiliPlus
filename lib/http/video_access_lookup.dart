import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/utils/accounts/account.dart' show NoAccount;
import 'package:PiliPlus/utils/content_filter.dart';
import 'package:PiliPlus/utils/wbi_sign.dart';
import 'package:dio/dio.dart';

/// Search and history often omit redirect_url and is_upower_exclusive.
/// Only inspect cards still mounted when their turn arrives. No disk history.
abstract final class VideoAccessLookup {
  static final _cache = <String, VideoAccess>{};
  static Future<void> _queue = Future<void>.value();
  static DateTime? _pausedUntil;

  static VideoAccess? cached(String? bvid) => _cache[bvid];

  static void remember(String bvid, VideoAccess access) {
    _cache.remove(bvid);
    if (_cache.length >= 512) _cache.remove(_cache.keys.first);
    _cache[bvid] = access;
  }

  static Future<VideoAccess?> resolve(String bvid, bool Function() mounted) {
    final lookup = _queue.then<VideoAccess?>((_) async {
      if (!mounted()) return null;
      if (_cache[bvid] case final known?) return known;
      if (_pausedUntil?.isAfter(DateTime.now()) == true) return null;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted()) return null;
      try {
        final res = await Request().get(
          Api.videoIntro,
          queryParameters: await WbiSign.makSign({'bvid': bvid}),
          options: Options(
            extra: const {'account': NoAccount()},
            receiveTimeout: const Duration(seconds: 5),
          ),
        );
        final body = res.data;
        if (body is Map &&
            body['code'] == 0 &&
            body['data'] is Map<String, dynamic>) {
          final access = VideoAccess.fromJson(body['data']);
          remember(bvid, access);
          return access;
        }
        if (res.statusCode != 200 ||
            (body is Map && const {-352, -412, -509}.contains(body['code']))) {
          _pausedUntil = DateTime.now().add(const Duration(minutes: 2));
        }
      } catch (_) {
        _pausedUntil = DateTime.now().add(const Duration(minutes: 2));
      }
      return null;
    });
    _queue = lookup.then<void>((_) {});
    return lookup;
  }
}
