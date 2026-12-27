import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entity/station.dart';
import '../../domain/entity/train_page.dart';
import '../../domain/repository/thsr_timetable_repository.dart';
import '../../domain/station_list.dart';
import '../datasource/thsr_api_service.dart';
import 'timetable_response_mapping.dart';

@LazySingleton(as: ThsrTimetableRepository)
class ThsrTimetableRepositoryImpl implements ThsrTimetableRepository {
  final ThsrApiService _apiService;
  List<Station>? _cachedStations;

  ThsrTimetableRepositoryImpl(this._apiService);

  @override
  Future<TrainPage> getDailyTimetable({
    required String origin,
    required String destination,
    required String date,
    required String? after,
    required int page,
  }) async {
    try {
      final response = await _apiService.getTimetable(
        origin,
        destination,
        date,
        after,
        page,
      );
      return TrainPage(
        total: response.total,
        trains: response.trains.map(thsrTrain).toList(),
      );
    } on DioException catch (e) {
      throwTimetableError(e);
    }
  }

  @override
  Future<List<Station>> getStations() async {
    if (_cachedStations != null) return _cachedStations!;
    final response = await _apiService.getStations();
    _cachedStations = response.stations
        .map((dto) => Station(
              stationId: dto.stationId,
              stationName: canonicalStationName(dto.nameZh),
              city: dto.city,
            ))
        .toList();
    return _cachedStations!;
  }
}
