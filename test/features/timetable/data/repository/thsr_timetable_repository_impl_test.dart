import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/data/datasource/tdx_thsr_api_service.dart';
import 'package:flutter_railway_timetable/features/timetable/data/datasource/thsr_api_service.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/tdx_thsr_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/timetable_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/data/repository/thsr_timetable_repository_impl.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';

@GenerateMocks([TdxThsrApiService, ThsrApiService])
import 'thsr_timetable_repository_impl_test.mocks.dart';

DioException _httpError(int statusCode) => DioException(
      requestOptions: RequestOptions(path: '/api/v1/thsr/timetable'),
      response: Response(
        requestOptions: RequestOptions(path: '/api/v1/thsr/timetable'),
        statusCode: statusCode,
      ),
      type: DioExceptionType.badResponse,
    );

void main() {
  late MockTdxThsrApiService mockTdxApiService;
  late MockThsrApiService mockApiService;
  late ThsrTimetableRepositoryImpl repository;

  setUp(() {
    mockTdxApiService = MockTdxThsrApiService();
    mockApiService = MockThsrApiService();
    repository = ThsrTimetableRepositoryImpl(mockTdxApiService, mockApiService);
  });

  const origin = '0990';
  const destination = '1070';
  const date = '2026-12-09';

  ThsrTrainDto makeTrain({
    String trainNo = '0803',
    String dep = '2026-12-09T08:00:00+08:00',
    String arr = '2026-12-09T09:45:00+08:00',
    ThsrFaresDto? fares = const ThsrFaresDto(unreserved: 1445),
  }) =>
      ThsrTrainDto(
        trainNo: trainNo,
        departureTime: DateTime.parse(dep),
        arrivalTime: DateTime.parse(arr),
        fares: fares,
      );

  void stubTimetable(List<ThsrTrainDto> trains, {int total = 40}) {
    when(mockApiService.getTimetable(any, any, any, any, any)).thenAnswer(
        (_) async => ThsrTimetableResponseDto(total: total, trains: trains));
  }

  Future<List<Train>> query({String after = '', int page = 1}) async =>
      (await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: after,
        page: page,
      ))
          .trains;

  group('ThsrTimetableRepositoryImpl.getDailyTimetable', () {
    test('班次轉成 Train：車種用預設的「高鐵」，票價用自由座', () async {
      stubTimetable([makeTrain()]);

      final page = await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: '07:30',
        page: 1,
      );

      expect(page.total, 40);
      expect(page.trains, const [
        Train(
          trainNo: '0803',
          trainTypeName: '高鐵',
          departureTime: '08:00',
          arrivalTime: '09:45',
          travelTime: '1 時 45 分',
          fare: 1445,
        ),
      ]);
    });

    test('送出的參數含出發時間（after）與頁碼', () async {
      stubTimetable([]);

      await query(after: '07:30', page: 3);

      verify(mockApiService.getTimetable(origin, destination, date, '07:30', 3))
          .called(1);
    });

    test('fares 是 null 時 Train 沒有票價', () async {
      stubTimetable([makeTrain(fares: null)]);

      final trains = await query();

      expect(trains.single.fare, isNull);
      expect(trains.single.trainNo, '0803');
    });

    test('unreserved 是 null 時 Train 沒有票價', () async {
      stubTimetable([makeTrain(fares: const ThsrFaresDto(unreserved: null))]);

      final trains = await query();

      expect(trains.single.fare, isNull);
    });

    test('跨過午夜才到達的班次，行車時間正確', () async {
      stubTimetable([
        makeTrain(
          dep: '2026-12-09T23:50:00+08:00',
          arr: '2026-12-10T00:35:00+08:00',
        ),
      ]);

      final train = (await query()).single;

      expect(train.arrivalTime, '00:35');
      expect(train.travelTime, '45 分');
    });

    test('404 變成「這天尚未提供」的領域例外', () async {
      when(mockApiService.getTimetable(any, any, any, any, any))
          .thenThrow(_httpError(404));

      expect(query, throwsA(isA<TimetableDateUnavailableException>()));
    });

    test('429 拋出含頻率超限訊息的例外', () async {
      when(mockApiService.getTimetable(any, any, any, any, any))
          .thenThrow(_httpError(429));

      expect(
        query,
        throwsA(isA<DioException>().having(
          (e) => e.message,
          'message',
          'API 請求頻率超限，請稍後再試',
        )),
      );
    });
  });

  group('ThsrTimetableRepositoryImpl.getStations', () {
    test('成功時回傳 Station 列表', () async {
      when(mockTdxApiService.getStations()).thenAnswer((_) async => [
            const TdxThsrStationDto(
              stationId: '1000',
              stationName: TdxThsrMultilingualName(zhTw: '台北', en: 'Taipei'),
            ),
            const TdxThsrStationDto(
              stationId: '9900',
              stationName: TdxThsrMultilingualName(zhTw: '左營', en: 'Zuoying'),
            ),
          ]);

      final result = await repository.getStations();

      expect(result, isA<List<Station>>());
      expect(result.length, 2);
      expect(result.first.stationId, '1000');
      expect(result.first.stationName, '臺北');
      verify(mockTdxApiService.getStations()).called(1);
    });

    test('快取命中：第二次呼叫不重複打 API', () async {
      when(mockTdxApiService.getStations()).thenAnswer((_) async => [
            const TdxThsrStationDto(stationId: '1000'),
          ]);

      await repository.getStations();
      await repository.getStations();

      verify(mockTdxApiService.getStations()).called(1);
    });
  });
}
