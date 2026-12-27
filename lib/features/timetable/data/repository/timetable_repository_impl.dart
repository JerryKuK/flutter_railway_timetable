import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/network/timetable_response_mapping.dart';
import '../../domain/entity/station.dart';
import '../../domain/entity/train_page.dart';
import '../../domain/repository/timetable_repository.dart';
import '../../domain/station_list.dart';
import '../datasource/thsr_api_service.dart';
import '../datasource/tra_api_service.dart';

@LazySingleton(as: TimetableRepository)
class TimetableRepositoryImpl implements TimetableRepository {
  final _RailwayEndpoints _tra;
  final _RailwayEndpoints _hsr;
  final _cachedStations = <RailwayType, List<Station>>{};

  TimetableRepositoryImpl(TraApiService traApi, ThsrApiService thsrApi)
      : _tra = _TraEndpoints(traApi),
        _hsr = _ThsrEndpoints(thsrApi);

  _RailwayEndpoints _endpoints(RailwayType railwayType) =>
      switch (railwayType) {
        RailwayType.tra => _tra,
        RailwayType.hsr => _hsr,
      };

  @override
  Future<TrainPage> getDailyTimetable({
    required RailwayType railwayType,
    required String origin,
    required String destination,
    required String date,
    required String? after,
    required int page,
  }) async {
    try {
      return await _endpoints(railwayType)
          .timetable(origin, destination, date, after, page);
    } on DioException catch (e) {
      throwTimetableError(e);
    }
  }

  @override
  Future<List<Station>> getStations(RailwayType railwayType) async {
    try {
      return _cachedStations[railwayType] ??=
          await _endpoints(railwayType).stations();
    } on DioException catch (e) {
      throw queryExceptionFrom(e);
    }
  }
}

/// 一個鐵路系統在後端的端點；回應已轉成領域物件。
abstract class _RailwayEndpoints {
  Future<TrainPage> timetable(
      String origin, String destination, String date, String? after, int page);

  Future<List<Station>> stations();
}

class _TraEndpoints implements _RailwayEndpoints {
  final TraApiService _api;

  _TraEndpoints(this._api);

  @override
  Future<TrainPage> timetable(String origin, String destination, String date,
      String? after, int page) async {
    final response =
        await _api.getTimetable(origin, destination, date, after, page);
    return TrainPage(
      total: response.total,
      trains: response.trains.map(traTrain).toList(),
    );
  }

  @override
  Future<List<Station>> stations() async {
    final response = await _api.getStations();
    return [
      for (final dto in response.stations)
        _station(dto.stationId, dto.nameZh, dto.city),
    ];
  }
}

class _ThsrEndpoints implements _RailwayEndpoints {
  final ThsrApiService _api;

  _ThsrEndpoints(this._api);

  @override
  Future<TrainPage> timetable(String origin, String destination, String date,
      String? after, int page) async {
    final response =
        await _api.getTimetable(origin, destination, date, after, page);
    return TrainPage(
      total: response.total,
      trains: response.trains.map(thsrTrain).toList(),
    );
  }

  @override
  Future<List<Station>> stations() async {
    final response = await _api.getStations();
    return [
      for (final dto in response.stations)
        _station(dto.stationId, dto.nameZh, dto.city),
    ];
  }
}

Station _station(String stationId, String nameZh, String city) => Station(
      stationId: stationId,
      stationName: canonicalStationName(nameZh),
      city: city,
    );
