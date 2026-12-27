import 'package:PiliPlus/utils/content_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContentFilter', () {
    test('detects charging metadata without matching ordinary titles', () {
      expect(
        ContentFilter.isCharging({
          'charging_pay': {'level': 1},
        }),
        isTrue,
      );
      expect(ContentFilter.isCharging({'title': '给手机充电的正确方法'}), isFalse);
    });

    test('detects nested charging and paid badges', () {
      expect(
        ContentFilter.isCharging({
          'cover_badge': {'text': '充电专属'},
        }),
        isTrue,
      );
      expect(
        ContentFilter.paidLabel({
          'badge': {'text': '大会员专享'},
        }),
        '大会员专享',
      );
      expect(ContentFilter.isPaid({'badge': '普通视频'}), isFalse);
    });

    test('detects charging flags returned by search endpoints', () {
      expect(ContentFilter.isCharging({'is_pay': 1}), isFalse);
      expect(ContentFilter.isPaid({'is_pay': 1}), isTrue);
      expect(ContentFilter.isCharging({'is_upower_exclusive': true}), isTrue);
      expect(ContentFilter.isCharging({'is_charging_arc': true}), isTrue);
      expect(ContentFilter.isCharging({'elec_arc_type': 1}), isTrue);
      expect(ContentFilter.isCharging({'is_charge_video': 0}), isFalse);
    });
  });

  test(
    'target URLs identify archive redirects, not keywords or normal seasons',
    () {
      for (final url in [
        '//www.bilibili.com/bangumi/play/ep42?x=1',
        'bilibili://bangumi/season/42',
        'https://www.bilibili.com/bangumi/play/ss20',
      ]) {
        expect(VideoAccess.fromJson({'redirect_url': url}).label, '切片');
      }
      expect(
        VideoAccess.fromJson({
          'title': '番剧切片 充电专属',
          'season_id': 12,
          'uri': 'bilibili://video/42',
        }).label,
        isNull,
      );
      expect(
        VideoAccess.fromJson({
          'uri': 'https://example.org/bangumi/play/ep42',
        }).label,
        isNull,
      );
      expect(
        VideoAccess.fromJson({
          'history': {'business': 'pgc', 'epid': 42},
          'uri': 'bilibili://bangumi/season/42',
        }).clip,
        isFalse,
      );
      expect(
        VideoAccess.fromJson({
          'card_goto': 'bangumi',
          'uri': 'bilibili://bangumi/season/42',
        }).clip,
        isFalse,
      );
    },
  );

  test('history, recommendation and mixed access flags are independent', () {
    final clip = VideoAccess.fromJson({
      'history': {'business': 'archive', 'epid': 42},
    });
    final charged = VideoAccess.fromJson({
      'badges': [
        {'text': '合作'},
        {'text': '充电专属'},
      ],
    });
    expect(clip.hiddenBy(hideClips: true, hideCharging: false), isTrue);
    expect(charged.hiddenBy(hideClips: true, hideCharging: false), isFalse);
    expect(charged.hiddenBy(hideClips: false, hideCharging: true), isTrue);
    expect(clip.merge(charged).label, '切片 · 充电专属');
    expect(
      clip.merge(charged).hiddenBy(hideClips: false, hideCharging: false),
      isFalse,
    );
    expect(
      VideoAccess.fromJson({
        'player_args': {'is_upower_exclusive': true},
      }).charging,
      isTrue,
    );
  });
}
