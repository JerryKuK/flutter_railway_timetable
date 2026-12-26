import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../dto/transfer_stations_response_dto.dart';
import '../dto/transfer_timetable_response_dto.dart';

part 'transfer_api_service.g.dart';

/// 後端的轉乘端點；base URL 由注入的 Dio 決定。
@RestApi()
abstract class TransferApiService {
  factory TransferApiService(Dio dio, {String baseUrl}) = _TransferApiService;

  @GET('/api/v1/transfers/stations')
  Future<TransferStationsResponseDto> getTransferStations();

  @GET('/api/v1/transfers/tra-to-thsr/timetable')
  Future<TraToThsrTimetableResponseDto> getTraToThsrTimetable(
    @Query('from') String from,
    @Query('via') String via,
    @Query('to') String to,
    @Query('date') String date,
    @Query('after') String after,
    @Query('page') int page,
  );

  @GET('/api/v1/transfers/thsr-to-tra/timetable')
  Future<ThsrToTraTimetableResponseDto> getThsrToTraTimetable(
    @Query('from') String from,
    @Query('via') String via,
    @Query('to') String to,
    @Query('date') String date,
    @Query('after') String after,
    @Query('page') int page,
  );
}
