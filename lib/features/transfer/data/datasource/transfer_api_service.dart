import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../dto/transfer_stations_response_dto.dart';

part 'transfer_api_service.g.dart';

/// 後端的轉乘端點；base URL 由注入的 Dio 決定。
@RestApi()
abstract class TransferApiService {
  factory TransferApiService(Dio dio, {String baseUrl}) = _TransferApiService;

  @GET('/api/v1/transfers/stations')
  Future<TransferStationsResponseDto> getTransferStations();
}
