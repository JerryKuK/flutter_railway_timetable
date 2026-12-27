import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/network/timetable_response_dto.dart';
import '../dto/station_response_dto.dart';

part 'thsr_api_service.g.dart';

/// 後端的高鐵端點；base URL 由注入的 Dio 決定。
@RestApi()
abstract class ThsrApiService {
  factory ThsrApiService(Dio dio, {String baseUrl}) = _ThsrApiService;

  @GET('/api/v1/thsr/stations')
  Future<ThsrStationsResponseDto> getStations();

  @GET('/api/v1/thsr/timetable')
  Future<ThsrTimetableResponseDto> getTimetable(
    @Query('from') String from,
    @Query('to') String to,
    @Query('date') String date,
    @Query('after') String? after,
    @Query('page') int page,
  );
}
