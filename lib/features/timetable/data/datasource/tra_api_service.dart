import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/network/timetable_response_dto.dart';
import '../dto/station_response_dto.dart';

part 'tra_api_service.g.dart';

/// 後端的台鐵端點；base URL 由注入的 Dio 決定。
@RestApi()
abstract class TraApiService {
  factory TraApiService(Dio dio, {String baseUrl}) = _TraApiService;

  @GET('/api/v1/tra/stations')
  Future<TraStationsResponseDto> getStations();

  @GET('/api/v1/tra/timetable')
  Future<TraTimetableResponseDto> getTimetable(
    @Query('from') String from,
    @Query('to') String to,
    @Query('date') String date,
    @Query('after') String? after,
    @Query('page') int page,
  );
}
