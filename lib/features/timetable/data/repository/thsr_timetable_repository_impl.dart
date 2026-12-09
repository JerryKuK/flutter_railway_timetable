import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entity/station.dart';
import '../../domain/entity/train.dart';
import '../../domain/entity/train_page.dart';
import '../../domain/repository/thsr_timetable_repository.dart';
import '../datasource/tdx_thsr_api_service.dart';
import '../datasource/thsr_api_service.dart';
import 'timetable_response_mapping.dart';

@LazySingleton(as: ThsrTimetableRepository)
class ThsrTimetableRepositoryImpl implements ThsrTimetableRepository {
  final TdxThsrApiService _tdxApiService;
  final ThsrApiService _apiService;
  List<Station>? _cachedStations;

  ThsrTimetableRepositoryImpl(
      @Named('thsr') this._tdxApiService, this._apiService);

  @override
  Future<TrainPage> getDailyTimetable({
    required String origin,
    required String destination,
    required String date,
    required String after,
    required int page,
  }) async {
    try {
      final response = await _apiService.getTimetable(
        origin,
        destination,
        date,
        after.isEmpty ? null : after,
        page,
      );
      return TrainPage(
        total: response.total,
        trains: response.trains
            .map((t) => Train(
                  trainNo: t.trainNo,
                  // 後端的高鐵班次沒有車種名稱
                  trainTypeName: '高鐵',
                  departureTime: taipeiClock(t.departureTime),
                  arrivalTime: taipeiClock(t.arrivalTime),
                  travelTime: travelTime(t.departureTime, t.arrivalTime),
                  fare: t.fares?.unreserved,
                ))
            .toList(),
      );
    } on DioException catch (e) {
      throwTimetableError(e);
    }
  }

  @override
  Future<List<Station>> getStations() async {
    if (_cachedStations != null) return _cachedStations!;
    final dtos = await _tdxApiService.getStations();
    _cachedStations = dtos
        .map((dto) => Station(
              stationId: dto.stationId,
              stationName: (dto.stationName?.zhTw ?? dto.stationId).replaceAll('台', '臺'),
            ))
        .toList();
    return _cachedStations!;
  }
}
