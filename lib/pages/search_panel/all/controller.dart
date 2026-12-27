import 'package:PiliPlus/models/common/search/search_type.dart';
import 'package:PiliPlus/pages/search_panel/video/controller.dart';

class SearchAllController extends SearchVideoController with SearchVideoMixin {
  SearchAllController({
    required super.keyword,
    required super.searchType,
    required super.tag,
  });

  // Keep the first tab's index and AV/BV shortcuts, including after a refresh.
  @override
  SearchType get searchType_ => SearchType.video;
}
