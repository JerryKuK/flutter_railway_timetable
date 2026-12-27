import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/data/datasource/tra_api_service.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/station_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/timetable_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/data/repository/timetable_repository_impl.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';

@GenerateMocks([TraApiService])
import 'timetable_repository_impl_test.mocks.dart';

DioException _httpError(int statusCode) => DioException(
      requestOptions: RequestOptions(path: '/api/v1/tra/timetable'),
      response: Response(
        requestOptions: RequestOptions(path: '/api/v1/tra/timetable'),
        statusCode: statusCode,
      ),
      type: DioExceptionType.badResponse,
    );

void main() {
  late MockTraApiService mockApiService;
  late TimetableRepositoryImpl repository;

  setUp(() {
    mockApiService = MockTraApiService();
    repository = TimetableRepositoryImpl(mockApiService);
  });

  group('TimetableRepositoryImpl.getDailyTimetable', () {
    const origin = '1000';
    const destination = '4400';
    const date = '2026-12-09';

    TraTrainDto makeTrain({
      String trainNo = '171',
      String typeName = '自強(3000)',
      String dep = '2026-12-09T08:15:00+08:00',
      String arr = '2026-12-09T11:57:00+08:00',
      TraFaresDto? fares = const TraFaresDto(adult: 843),
    }) =>
        TraTrainDto(
          trainNo: trainNo,
          trainTypeNameZh: typeName,
          departureTime: DateTime.parse(dep),
          arrivalTime: DateTime.parse(arr),
          fares: fares,
        );

    void stubTimetable(List<TraTrainDto> trains, {int total = 57}) {
      when(mockApiService.getTimetable(any, any, any, any, any)).thenAnswer(
          (_) async => TraTimetableResponseDto(total: total, trains: trains));
    }

    test('班次與成人票價轉成 Train，並帶回總數', () async {
      stubTimetable([makeTrain()]);

      final page = await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: '08:00',
        page: 1,
      );

      expect(page.total, 57);
      expect(page.trains, const [
        Train(
          trainNo: '171',
          trainTypeName: '自強(3000)',
          departureTime: '08:15',
          arrivalTime: '11:57',
          travelTime: '3 時 42 分',
          fare: 843,
        ),
      ]);
    });

    test('送出的參數含出發時間（after）與頁碼', () async {
      stubTimetable([]);

      await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: '08:00',
        page: 2,
      );

      verify(mockApiService.getTimetable(origin, destination, date, '08:00', 2))
          .called(1);
    });

    test('沒有指定出發時間時不送 after', () async {
      stubTimetable([]);

      await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: null,
        page: 1,
      );

      verify(mockApiService.getTimetable(origin, destination, date, null, 1))
          .called(1);
    });

    test('fares 是 null 時 Train 沒有票價，其餘欄位照常', () async {
      stubTimetable([makeTrain(fares: null)]);

      final page = await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: null,
        page: 1,
      );

      expect(page.trains.single.fare, isNull);
      expect(page.trains.single.trainNo, '171');
    });

    test('跨過午夜才到達的班次，行車時間以完整日期時間相減', () async {
      stubTimetable([
        makeTrain(
          dep: '2026-12-09T23:30:00+08:00',
          arr: '2026-12-10T00:40:00+08:00',
        ),
      ]);

      final page = await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: null,
        page: 1,
      );

      final train = page.trains.single;
      expect(train.departureTime, '23:30');
      expect(train.arrivalTime, '00:40');
      expect(train.travelTime, '1 時 10 分');
    });

    test('時間以台北時區顯示，不受回應的時區表示法影響', () async {
      stubTimetable([
        makeTrain(dep: '2026-12-09T00:15:00Z', arr: '2026-12-09T00:45:00Z'),
      ]);

      final page = await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: null,
        page: 1,
      );

      expect(page.trains.single.departureTime, '08:15');
      expect(page.trains.single.travelTime, '30 分');
    });

    test('200 且沒有班次時回傳空的一頁', () async {
      stubTimetable([], total: 0);

      final page = await repository.getDailyTimetable(
        origin: origin,
        destination: destination,
        date: date,
        after: null,
        page: 1,
      );

      expect(page.trains, isEmpty);
      expect(page.total, 0);
    });

    test('404 變成「這天尚未提供」的領域例外', () async {
      when(mockApiService.getTimetable(any, any, any, any, any))
          .thenThrow(_httpError(404));

      expect(
        () => repository.getDailyTimetable(
          origin: origin,
          destination: destination,
          date: date,
          after: null,
          page: 1,
        ),
        throwsA(isA<TimetableDateUnavailableException>()),
      );
    });

    test('429 拋出含頻率超限訊息的例外', () async {
      when(mockApiService.getTimetable(any, any, any, any, any))
          .thenThrow(_httpError(429));

      expect(
        () => repository.getDailyTimetable(
          origin: origin,
          destination: destination,
          date: date,
          after: null,
          page: 1,
        ),
        throwsA(isA<DioException>().having(
          (e) => e.message,
          'message',
          'API 請求頻率超限，請稍後再試',
        )),
      );
    });
  });

  group('TimetableRepositoryImpl.getStations', () {
    test('車站的代碼、中文站名、縣市來自後端', () async {
      when(mockApiService.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '臺北', city: '臺北市'),
          TraStationDto(stationId: '4400', nameZh: '高雄', city: '高雄市'),
        ]),
      );

      final result = await repository.getStations();

      expect(result, const [
        Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
        Station(stationId: '4400', stationName: '高雄', city: '高雄市'),
      ]);
    });

    test('站名的「台」換成「臺」', () async {
      when(mockApiService.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '台北', city: '臺北市'),
        ]),
      );

      final result = await repository.getStations();

      expect(result.single.stationName, '臺北');
    });

    test('縣市是空字串的車站保留空字串', () async {
      when(mockApiService.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '9999', nameZh: '某站', city: ''),
        ]),
      );

      final result = await repository.getStations();

      expect(result.single.city, '');
    });

    test('第二次呼叫用記憶體快取，不再打後端', () async {
      when(mockApiService.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '臺北', city: '臺北市'),
        ]),
      );

      await repository.getStations();
      await repository.getStations();

      verify(mockApiService.getStations()).called(1);
    });
  });
}
