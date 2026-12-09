import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entity/station.dart';
import '../../domain/entity/train.dart';
import '../../domain/entity/train_page.dart';
import '../../domain/repository/timetable_repository.dart';
import '../datasource/tdx_tra_api_service.dart';
import '../datasource/tra_api_service.dart';
import 'timetable_response_mapping.dart';

@LazySingleton(as: TimetableRepository)
class TimetableRepositoryImpl implements TimetableRepository {
  final TdxTraApiService _tdxApiService;
  final TraApiService _apiService;
  List<Station>? _cachedStations;

  TimetableRepositoryImpl(this._tdxApiService, this._apiService);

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
                  trainTypeName: t.trainTypeNameZh,
                  departureTime: taipeiClock(t.departureTime),
                  arrivalTime: taipeiClock(t.arrivalTime),
                  travelTime: travelTime(t.departureTime, t.arrivalTime),
                  fare: t.fares?.adult,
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
              stationName: dto.stationName?.zhTw ?? dto.stationId,
              city: dto.city ?? '',
            ))
        .toList();
    return _cachedStations!;
  }
}
