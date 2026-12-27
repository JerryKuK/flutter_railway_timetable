import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../../timetable/domain/station_list.dart';
import '../../../timetable/data/repository/timetable_response_mapping.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_first_leg.dart';
import '../../domain/entity/transfer_page.dart';
import '../../domain/entity/transfer_query.dart';
import '../../domain/entity/transfer_station.dart';
import '../../domain/repository/transfer_repository.dart';
import '../datasource/transfer_api_service.dart';
import '../dto/transfer_stations_response_dto.dart';

@LazySingleton(as: TransferRepository)
class TransferRepositoryImpl implements TransferRepository {
  final TransferApiService _apiService;
  List<TransferStation>? _cachedTransferStations;

  TransferRepositoryImpl(this._apiService);

  @override
  Future<List<TransferStation>> getTransferStations() async {
    if (_cachedTransferStations != null) return _cachedTransferStations!;
    final response = await _apiService.getTransferStations();
    _cachedTransferStations = response.transferStations
        .map((dto) => TransferStation(
              tra: _toStation(dto.tra),
              hsr: _toStation(dto.thsr),
            ))
        .toList();
    return _cachedTransferStations!;
  }

  @override
  Future<TransferPage> getTransferTimetable(
    TransferQuery query, {
    required int page,
  }) async {
    try {
      return switch (query.direction) {
        TransferDirection.traToHsr => await _getTraToHsr(query, page),
        TransferDirection.hsrToTra => await _getHsrToTra(query, page),
      };
    } on DioException catch (e) {
      throwTimetableError(e);
    }
  }

  Future<TransferPage> _getTraToHsr(TransferQuery query, int page) async {
    final response = await _apiService.getTraToThsrTimetable(
      query.departure.stationId,
      query.transferStation.tra.stationId,
      query.arrival.stationId,
      query.date,
      query.time,
      page,
    );
    return TransferPage(
      total: response.total,
      firstLegs: response.trains
          .map((first) => TransferFirstLeg(
                train: traTrain(first),
                secondLegs: first.secondLegs
                    .map((second) => TransferSecondLeg(
                          train: thsrTrain(second),
                          transferMinutes: second.transferMinutes,
                        ))
                    .toList(),
              ))
          .toList(),
    );
  }

  Future<TransferPage> _getHsrToTra(TransferQuery query, int page) async {
    final response = await _apiService.getThsrToTraTimetable(
      query.departure.stationId,
      query.transferStation.hsr.stationId,
      query.arrival.stationId,
      query.date,
      query.time,
      page,
    );
    return TransferPage(
      total: response.total,
      firstLegs: response.trains
          .map((first) => TransferFirstLeg(
                train: thsrTrain(first),
                secondLegs: first.secondLegs
                    .map((second) => TransferSecondLeg(
                          train: traTrain(second),
                          transferMinutes: second.transferMinutes,
                        ))
                    .toList(),
              ))
          .toList(),
    );
  }

  Station _toStation(TransferStationSideDto dto) => Station(
        stationId: dto.stationId,
        stationName: canonicalStationName(dto.nameZh),
      );
}
