import '../../../core/enums/railway_type.dart';
import '../../timetable/domain/entity/station.dart';

/// 記下旅客剛查的路線，讓桌面小工具的選站畫面把這兩站排在最前面。
abstract interface class SearchedRouteRecorder {
  /// 失敗不往外拋：桌面小工具沒更新，不該影響查詢。
  Future<void> record({
    required RailwayType railwayType,
    required Station departure,
    required Station arrival,
  });
}
