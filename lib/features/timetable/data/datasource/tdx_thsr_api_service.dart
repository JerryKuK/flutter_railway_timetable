import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../dto/tdx_thsr_response_dto.dart';

part 'tdx_thsr_api_service.g.dart';

@RestApi(baseUrl: 'https://tdx.transportdata.tw')
abstract class TdxThsrApiService {
  factory TdxThsrApiService(Dio dio, {String baseUrl}) = _TdxThsrApiService;

  @GET('/api/basic/v2/Rail/THSR/Station')
  Future<List<TdxThsrStationDto>> getStations({
    @Query('\$format') String format = 'JSON',
  });
}
