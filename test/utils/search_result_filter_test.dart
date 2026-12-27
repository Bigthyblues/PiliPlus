import 'package:PiliPlus/utils/search_result_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('detects classroom results without hiding regular videos', () {
    expect(SearchResultFilter.isCheese(type: 'ketang'), isTrue);
    expect(SearchResultFilter.isCheese(type: 'CHEESE'), isTrue);
    expect(
      SearchResultFilter.isCheese(url: 'https://bilibili.com/cheese/play/1'),
      isTrue,
    );
    expect(SearchResultFilter.isCheese(tag: '课堂'), isTrue);
    expect(SearchResultFilter.isCheese(type: 'video', tag: '教程'), isFalse);
  });

  test('long Chinese sentences use partial literal matches', () {
    const query = '我想学习如何制作一个巧克力蛋糕';
    final tokens = SearchResultFilter.queryTokens(query);

    expect(tokens, contains('巧克'));
    expect(tokens, contains('蛋糕'));
    expect(
      SearchResultFilter.matchScore(query, ['新手巧克力蛋糕制作教程']),
      greaterThan(0),
    );
  });

  test('English terms remain separate and case insensitive', () {
    expect(
      SearchResultFilter.matchScore('Flutter State Management', [
        'A flutter state tutorial',
      ]),
      2,
    );
  });

  test('rejects non-video types and disguised live links before parsing', () {
    for (final type in [
      'live_room',
      'live',
      'media_ft',
      'media_bangumi',
      'article',
      'bili_user',
      'activity',
      'esports',
      'ad',
    ]) {
      expect(SearchResultFilter.isVideo({'type': type, 'aid': 23}), isFalse);
    }
    expect(
      SearchResultFilter.isVideo({
        'type': 'video',
        'aid': 23,
        'arcurl': '//live.bilibili.com/23',
      }),
      isFalse,
    );
    expect(
      SearchResultFilter.isVideo({
        'type': 'video',
        'aid': 23,
        'arcurl': '//www.bilibili.com/video/BVabc',
      }),
      isTrue,
    );
    expect(
      SearchResultFilter.isVideo({'type': 'video', 'aid': 23, 'is_ad': true}),
      isFalse,
    );
    expect(SearchResultFilter.isVideo({'type': 'ketang', 'aid': 23}), isTrue);
  });

  test(
    'zero matches are distinguishable from tags, author and embedded HTML',
    () {
      expect(SearchResultFilter.matchScore('AI', ['daily mail']), 0);
      expect(SearchResultFilter.matchScore('ＰＩＬＩ', ['<em>Pili</em> 教程']), 1);
      expect(SearchResultFilter.matchScore('手绘动画', ['今天吃什么', '厨房', 'up']), 0);
      expect(SearchResultFilter.matchScore('节奏', [null, '节奏游戏']), 1);
      expect(SearchResultFilter.matchScore('🐈', ['猫']), greaterThan(0));
    },
  );
}
