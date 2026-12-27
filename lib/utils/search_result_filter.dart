abstract final class SearchResultFilter {
  static final _words = RegExp(
    r'[\u3400-\u9fff]+|[a-z0-9]+|[\p{L}\p{N}]+',
    unicode: true,
  );
  static final _cjk = RegExp(r'^[\u3400-\u9fff]+$');
  static final _markup = RegExp(r'<[^>]*>');
  static final _ascii = RegExp(r'^[a-z0-9]+$');

  static String normalize(String text) => text
      .replaceAll(_markup, '')
      .replaceAllMapped(
        RegExp(r'[！-～]'),
        (m) => String.fromCharCode(m[0]!.codeUnitAt(0) - 0xfee0),
      )
      .toLowerCase();

  // Some video searches include live-room or media rows even on page two.
  static bool isVideo(Map<String, dynamic> row) {
    final type = row['type'];
    if (type != null &&
        !const {'video', 'av', 'archive', 'ketang', 'cheese'}.contains(type)) {
      return false;
    }
    if (const {
      'live',
      'live_room',
      'article',
      'bili_user',
    }.contains(row['goto']))
      return false;
    for (final key in const ['arcurl', 'uri', 'url', 'jump_url']) {
      final target = row[key];
      if (target is! String) continue;
      final host = Uri.tryParse(target)?.host;
      if (const {
        'live.bilibili.com',
        'space.bilibili.com',
        'live',
        'live-room',
      }.contains(host))
        return false;
    }
    if (row['is_ad'] == true || row['is_ad'] == 1 || row['ad_info'] != null)
      return false;
    return isCheese(type: type) ||
        (row['aid'] is int && row['aid'] > 0) ||
        (row['bvid'] is String && (row['bvid'] as String).isNotEmpty);
  }

  static bool isCheese({String? type, String? url, String? tag}) =>
      const {'ketang', 'cheese'}.contains(type?.toLowerCase()) ||
      (url?.toLowerCase().contains('/cheese/') ?? false) ||
      const {'cheese', '课堂'}.contains(tag?.toLowerCase());

  static List<String> queryTokens(String keyword) {
    final segments = _words.allMatches(normalize(keyword)).map((m) => m[0]!);
    return {
      for (final segment in segments)
        if (segment.length > 2 && _cjk.hasMatch(segment))
          for (var i = 0; i < segment.length - 1; i++)
            segment.substring(i, i + 2)
        else
          segment,
    }.toList();
  }

  static int matchScore(String keyword, Iterable<String?> fields) {
    final haystack = normalize(fields.whereType<String>().join(' '));
    final tokens = queryTokens(keyword);
    if (tokens.isEmpty)
      return 1; // Preserve emoji and punctuation-only queries.
    return tokens.where((token) {
      if (_ascii.hasMatch(token)) {
        return RegExp('(^|[^a-z0-9])$token(?![a-z0-9])').hasMatch(haystack);
      }
      return haystack.contains(token);
    }).length;
  }
}
