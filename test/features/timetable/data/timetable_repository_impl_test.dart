import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/timetable/data/datasource/thsr_api_service.dart';
import 'package:flutter_railway_timetable/features/timetable/data/datasource/tra_api_service.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/station_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/timetable_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/data/repository/timetable_repository_impl.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_query_exception.dart';

@GenerateMocks([TraApiService, ThsrApiService])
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
  late MockTraApiService mockTraApi;
  late MockThsrApiService mockThsrApi;
  late TimetableRepositoryImpl repository;

  setUp(() {
    mockTraApi = MockTraApiService();
    mockThsrApi = MockThsrApiService();
    repository = TimetableRepositoryImpl(mockTraApi, mockThsrApi);
  });

  group('台鐵的時刻表', () {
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
      when(mockTraApi.getTimetable(any, any, any, any, any)).thenAnswer(
          (_) async => TraTimetableResponseDto(total: total, trains: trains));
    }

    test('班次與成人票價轉成 Train，並帶回總數', () async {
      stubTimetable([makeTrain()]);

      final page = await repository.getDailyTimetable(
        railwayType: RailwayType.tra,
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
        railwayType: RailwayType.tra,
        origin: origin,
        destination: destination,
        date: date,
        after: '08:00',
        page: 2,
      );

      verify(mockTraApi.getTimetable(origin, destination, date, '08:00', 2))
          .called(1);
      verifyZeroInteractions(mockThsrApi);
    });

    test('沒有指定出發時間時不送 after', () async {
      stubTimetable([]);

      await repository.getDailyTimetable(
        railwayType: RailwayType.tra,
        origin: origin,
        destination: destination,
        date: date,
        after: null,
        page: 1,
      );

      verify(mockTraApi.getTimetable(origin, destination, date, null, 1))
          .called(1);
    });

    test('fares 是 null 時 Train 沒有票價，其餘欄位照常', () async {
      stubTimetable([makeTrain(fares: null)]);

      final page = await repository.getDailyTimetable(
        railwayType: RailwayType.tra,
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
        railwayType: RailwayType.tra,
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
        railwayType: RailwayType.tra,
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
        railwayType: RailwayType.tra,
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
      when(mockTraApi.getTimetable(any, any, any, any, any))
          .thenThrow(_httpError(404));

      expect(
        () => repository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: origin,
          destination: destination,
          date: date,
          after: null,
          page: 1,
        ),
        throwsA(isA<TimetableDateUnavailableException>()),
      );
    });

    test('429 換成原因是頻率超限的查詢失敗', () async {
      when(mockTraApi.getTimetable(any, any, any, any, any))
          .thenThrow(_httpError(429));

      expect(
        () => repository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: origin,
          destination: destination,
          date: date,
          after: null,
          page: 1,
        ),
        throwsA(isA<TimetableQueryException>().having(
            (e) => e.reason, 'reason', TimetableQueryFailure.rateLimited)),
      );
    });

    test('其他網路失敗換成原因是其他的查詢失敗', () async {
      when(mockTraApi.getTimetable(any, any, any, any, any)).thenThrow(
          DioException(
        requestOptions: RequestOptions(path: ''),
        type: DioExceptionType.connectionError,
        message: 'Connection refused',
      ));

      expect(
        () => repository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: origin,
          destination: destination,
          date: date,
          after: null,
          page: 1,
        ),
        throwsA(isA<TimetableQueryException>()
            .having((e) => e.reason, 'reason', TimetableQueryFailure.other)),
      );
    });

    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      test('$type 換成原因是逾時的查詢失敗', () async {
        when(mockTraApi.getTimetable(any, any, any, any, any)).thenThrow(
            DioException(requestOptions: RequestOptions(path: ''), type: type));

        expect(
          () => repository.getDailyTimetable(
            railwayType: RailwayType.tra,
            origin: origin,
            destination: destination,
            date: date,
            after: null,
            page: 1,
          ),
          throwsA(isA<TimetableQueryException>().having(
              (e) => e.reason, 'reason', TimetableQueryFailure.timeout)),
        );
      });
    }
  });

  group('台鐵的車站清單', () {
    test('車站的代碼、中文站名、縣市來自後端', () async {
      when(mockTraApi.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '臺北', city: '臺北市'),
          TraStationDto(stationId: '4400', nameZh: '高雄', city: '高雄市'),
        ]),
      );

      final result = await repository.getStations(RailwayType.tra);

      expect(result, const [
        Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
        Station(stationId: '4400', stationName: '高雄', city: '高雄市'),
      ]);
    });

    test('站名的「台」換成「臺」', () async {
      when(mockTraApi.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '台北', city: '臺北市'),
        ]),
      );

      final result = await repository.getStations(RailwayType.tra);

      expect(result.single.stationName, '臺北');
    });

    test('縣市是空字串的車站保留空字串', () async {
      when(mockTraApi.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '9999', nameZh: '某站', city: ''),
        ]),
      );

      final result = await repository.getStations(RailwayType.tra);

      expect(result.single.city, '');
    });

    test('第二次呼叫用記憶體快取，不再打後端', () async {
      when(mockTraApi.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '臺北', city: '臺北市'),
        ]),
      );

      await repository.getStations(RailwayType.tra);
      await repository.getStations(RailwayType.tra);

      verify(mockTraApi.getStations()).called(1);
    });

    test('失敗的那次不留在快取，下一次重新向後端取', () async {
      when(mockTraApi.getStations()).thenThrow(_httpError(503));
      await expectLater(
        () => repository.getStations(RailwayType.tra),
        throwsA(isA<TimetableQueryException>()),
      );

      when(mockTraApi.getStations()).thenAnswer(
        (_) async => const TraStationsResponseDto(stations: [
          TraStationDto(stationId: '1000', nameZh: '臺北', city: '臺北市'),
        ]),
      );

      expect(await repository.getStations(RailwayType.tra), const [
        Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
      ]);
    });

    test('逾時換成原因是逾時的查詢失敗', () async {
      when(mockTraApi.getStations()).thenThrow(DioException(
        requestOptions: RequestOptions(path: ''),
        type: DioExceptionType.connectionTimeout,
      ));

      expect(
        () => repository.getStations(RailwayType.tra),
        throwsA(isA<TimetableQueryException>()
            .having((e) => e.reason, 'reason', TimetableQueryFailure.timeout)),
      );
    });

    test('429 換成原因是頻率超限的查詢失敗', () async {
      when(mockTraApi.getStations()).thenThrow(_httpError(429));

      expect(
        () => repository.getStations(RailwayType.tra),
        throwsA(isA<TimetableQueryException>().having(
            (e) => e.reason, 'reason', TimetableQueryFailure.rateLimited)),
      );
    });

    test('車站清單沒有「這天尚未提供」：404 換成原因是其他的查詢失敗', () async {
      when(mockTraApi.getStations()).thenThrow(_httpError(404));

      expect(
        () => repository.getStations(RailwayType.tra),
        throwsA(isA<TimetableQueryException>()
            .having((e) => e.reason, 'reason', TimetableQueryFailure.other)),
      );
    });
  });

  group('高鐵', () {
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
      when(mockThsrApi.getTimetable(any, any, any, any, any)).thenAnswer(
          (_) async => ThsrTimetableResponseDto(total: total, trains: trains));
    }

    Future<List<Train>> query({String? after, int page = 1}) async =>
        (await repository.getDailyTimetable(
          railwayType: RailwayType.hsr,
          origin: origin,
          destination: destination,
          date: date,
          after: after,
          page: page,
        ))
            .trains;

    group('時刻表', () {
      test('班次轉成 Train：車種用預設的「高鐵」，票價用自由座', () async {
        stubTimetable([makeTrain()]);

        final page = await repository.getDailyTimetable(
          railwayType: RailwayType.hsr,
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

        verify(mockThsrApi.getTimetable(origin, destination, date, '07:30', 3))
            .called(1);
        verifyZeroInteractions(mockTraApi);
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
    });

    group('車站清單', () {
      test('車站的代碼、中文站名與縣市來自後端，站名的「台」換成「臺」', () async {
        when(mockThsrApi.getStations()).thenAnswer(
          (_) async => const ThsrStationsResponseDto(stations: [
            ThsrStationDto(stationId: '1000', nameZh: '台北', city: '臺北市'),
            ThsrStationDto(stationId: '1070', nameZh: '左營', city: '高雄市'),
          ]),
        );

        final result = await repository.getStations(RailwayType.hsr);

        expect(result, const [
          Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
          Station(stationId: '1070', stationName: '左營', city: '高雄市'),
        ]);
      });

      test('逾時換成原因是逾時的查詢失敗', () async {
        when(mockThsrApi.getStations()).thenThrow(DioException(
          requestOptions: RequestOptions(path: ''),
          type: DioExceptionType.receiveTimeout,
        ));

        expect(
          () => repository.getStations(RailwayType.hsr),
          throwsA(isA<TimetableQueryException>().having(
              (e) => e.reason, 'reason', TimetableQueryFailure.timeout)),
        );
      });

      test('第二次呼叫用記憶體快取，不再打後端', () async {
        when(mockThsrApi.getStations()).thenAnswer(
          (_) async => const ThsrStationsResponseDto(stations: [
            ThsrStationDto(stationId: '1000', nameZh: '台北', city: '臺北市'),
          ]),
        );

        await repository.getStations(RailwayType.hsr);
        await repository.getStations(RailwayType.hsr);

        verify(mockThsrApi.getStations()).called(1);
      });
    });
  });

  test('台鐵與高鐵的車站清單各自快取，不會拿到對方的', () async {
    when(mockTraApi.getStations()).thenAnswer(
      (_) async => const TraStationsResponseDto(stations: [
        TraStationDto(stationId: '1000', nameZh: '臺北', city: '臺北市'),
      ]),
    );
    when(mockThsrApi.getStations()).thenAnswer(
      (_) async => const ThsrStationsResponseDto(stations: [
        ThsrStationDto(stationId: '0990', nameZh: '南港', city: '臺北市'),
      ]),
    );

    await repository.getStations(RailwayType.tra);
    final hsr = await repository.getStations(RailwayType.hsr);
    final tra = await repository.getStations(RailwayType.tra);
    await repository.getStations(RailwayType.hsr);

    expect(tra.single.stationName, '臺北');
    expect(hsr.single.stationName, '南港');
    verify(mockTraApi.getStations()).called(1);
    verify(mockThsrApi.getStations()).called(1);
  });
}
