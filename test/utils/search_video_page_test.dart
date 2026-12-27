import 'dart:io';

import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/models/common/search/search_type.dart';
import 'package:PiliPlus/models/search/result.dart';
import 'package:PiliPlus/pages/search_panel/all/controller.dart';
import 'package:PiliPlus/utils/global_data.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

class _Search extends SearchAllController {
  _Search() : super(keyword: '教程', searchType: SearchType.all, tag: 'test');

  @override
  Future<LoadingState<SearchVideoData>> fetchVideoPage() async {
    expect(searchType_, SearchType.video);
    return Success(
      SearchVideoData.fromJson({
        'numPages': 5,
        'result': [
          {'type': 'live_room', 'roomid': 10},
          {'type': 'media_ft', 'aid': 7},
          {'type': 'video', 'aid': 1, 'mid': 17, 'title': '教程'},
          {'type': 'video', 'aid': 2, 'title': '娱乐'},
          {
            'type': 'video',
            'aid': 3,
            'title': '教程',
            'is_upower_exclusive': true,
          },
          {
            'type': 'video',
            'aid': 4,
            'title': '教程',
            'redirect_url': '/bangumi/play/ep42',
          },
          if (page >= 4) ...[
            {'type': 'video', 'aid': 5, 'title': '如何画画', 'tag': '教程'},
            {'type': 'video', 'aid': 6, 'title': '剪辑教程', 'description': '教程'},
          ],
        ],
      }),
    );
  }
}

void main() {
  late Directory tmp;
  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('pili-search-');
    Hive.init(tmp.path);
    GStorage.setting = await Hive.openBox('setting');
    GStorage.localCache = await Hive.openBox('localCache');
    await GStorage.setting.put(SettingBoxKey.horizontalScreen, false);
    GlobalData().blackMids.add(17);
  });
  tearDownAll(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test(
    'mixed and empty pages preserve sorting, blacklist and continuation',
    () async {
      final search = _Search();
      await GStorage.setting.put(SettingBoxKey.hideChargingVideos, true);
      await GStorage.setting.put(SettingBoxKey.hidePgcClips, true);
      await search.queryData();
      expect(search.canContinue, isTrue);
      expect(search.isEnd, isFalse);
      expect(search.page, 4);
      await search.continueSearch();
      expect(search.loadingState.value.data!.map((v) => v.aid), [5, 6]);
      expect(search.canContinue, isFalse);
      await GStorage.setting.put(SettingBoxKey.hidePgcClips, false);
      await search.onRefresh();
      expect(search.loadingState.value.data!.single.access.clip, isTrue);
      await GStorage.setting.put(SettingBoxKey.hideChargingVideos, false);
      await GStorage.setting.put(SettingBoxKey.strictSearchResults, false);
      await search.onRefresh();
      expect(search.loadingState.value.data!.map((v) => v.aid), [2, 3, 4]);
    },
  );
}
