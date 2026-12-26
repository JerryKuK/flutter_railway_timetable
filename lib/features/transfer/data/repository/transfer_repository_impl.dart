import 'package:injectable/injectable.dart';
import '../../../timetable/domain/entity/station.dart';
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

  Station _toStation(TransferStationSideDto dto) => Station(
        stationId: dto.stationId,
        stationName: dto.nameZh.replaceAll('臺', '台'),
      );
}
