import 'package:PiliPlus/common/widgets/video_card/access_badge.dart';
import 'package:PiliPlus/http/video_access_lookup.dart';
import 'package:PiliPlus/models/search/result.dart';
import 'package:PiliPlus/models_new/history/list.dart';
import 'package:PiliPlus/utils/content_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('search and history models preserve redirect and charging signals', () {
    final video = SearchVideoItemModel.fromJson({
      'type': 'video',
      'title': '<em>纪录</em>片',
      'duration': '02:31',
      'redirect_url': 'https://www.bilibili.com/bangumi/play/ep22',
    });
    expect(video.access.clip, isTrue);
    expect(video.title, '纪录片');
    final history = HistoryItemModel.fromJson({
      'is_fav': 1,
      'history': {'business': 'archive', 'is_charging_arc': true},
    });
    expect(history.access.charging, isTrue);
    expect(history.isFav, 1);
  });

  testWidgets('history cover prefers access flags over ordinary labels', (
    tester,
  ) async {
    VideoAccessLookup.remember('BVtest', const VideoAccess(charging: true));
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 160,
            height: 100,
            child: Stack(
              children: [
                AccessBadge(
                  key: ValueKey('cover'),
                  access: VideoAccess(clip: true),
                  bvid: 'BVtest',
                  fallback: Text('已收藏'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('切片 · 充电专属'), findsOneWidget);
    expect(find.text('已收藏'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
