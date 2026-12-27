import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train_page.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart';
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_event.dart';
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_state.dart';

@GenerateMocks([TimetableRepository])
import 'timetable_bloc_test.mocks.dart';

void main() {
  late MockTimetableRepository mockRepository;

  const loadEvent = TimetableEvent.load(
    railwayType: RailwayType.tra,
    origin: '1000',
    destination: '4400',
    date: '2026-12-09',
    time: '08:00',
  );

  const tTrains = [
    Train(
      trainNo: '171',
      trainTypeName: '自強(3000)',
      departureTime: '08:15',
      arrivalTime: '11:57',
      travelTime: '3 時 42 分',
      fare: 843,
    ),
  ];

  // 任何參數的班次查詢
  Future<TrainPage> anyQuery() => mockRepository.getDailyTimetable(
        railwayType: anyNamed('railwayType'),
        origin: anyNamed('origin'),
        destination: anyNamed('destination'),
        date: anyNamed('date'),
        after: anyNamed('after'),
        page: anyNamed('page'),
      );

  // 已載入 [pages]（第 1 頁起）的分頁狀態
  TimetableState loaded(List<List<Train>> pages,
          {required bool hasNextPage,
          Object? error,
          bool isLoading = false}) =>
      TimetableState.loaded(PagingState<int, Train>(
        pages: pages,
        keys: [for (var i = 1; i <= pages.length; i++) i],
        hasNextPage: hasNextPage,
        error: error,
        isLoading: isLoading,
      ));

  Train train(String no) => Train(
        trainNo: no,
        trainTypeName: '區間',
        departureTime: '09:00',
        arrivalTime: '09:30',
        travelTime: '30 分',
      );

  // 依頁碼回傳的班次查詢
  Future<TrainPage> pageQuery(int page) => mockRepository.getDailyTimetable(
        railwayType: anyNamed('railwayType'),
        origin: anyNamed('origin'),
        destination: anyNamed('destination'),
        date: anyNamed('date'),
        after: anyNamed('after'),
        page: page,
      );

  final timeout = DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.connectionTimeout,
  );

  TimetableBloc buildBloc() => TimetableBloc(mockRepository);

  setUp(() {
    mockRepository = MockTimetableRepository();
  });

  group('TimetableBloc', () {
    blocTest<TimetableBloc, TimetableState>(
      '載入時以出發時間為 after 查第一頁，顯示後端回的班次',
      build: buildBloc,
      setUp: () {
        when(mockRepository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: '1000',
          destination: '4400',
          date: '2026-12-09',
          after: '08:00',
          page: 1,
        )).thenAnswer((_) async => const TrainPage(trains: tTrains, total: 57));
      },
      act: (bloc) => bloc.add(loadEvent),
      expect: () => [
        const TimetableState.loading(),
        loaded([tTrains], hasNextPage: true),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '載入事件帶的是高鐵時，第一頁、下一頁、重試都以高鐵查詢',
      build: buildBloc,
      setUp: () {
        when(anyQuery()).thenAnswer(
            (_) async => TrainPage(trains: [train('0803')], total: 2));
      },
      act: (bloc) async {
        bloc.add(const TimetableEvent.load(
          railwayType: RailwayType.hsr,
          origin: '0990',
          destination: '1070',
          date: '2026-12-09',
        ));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.retry());
      },
      verify: (_) {
        verify(mockRepository.getDailyTimetable(
          railwayType: RailwayType.hsr,
          origin: '0990',
          destination: '1070',
          date: '2026-12-09',
          after: null,
          page: 1,
        )).called(2);
        verify(mockRepository.getDailyTimetable(
          railwayType: RailwayType.hsr,
          origin: '0990',
          destination: '1070',
          date: '2026-12-09',
          after: null,
          page: 2,
        )).called(1);
        verifyNoMoreInteractions(mockRepository);
      },
    );

    blocTest<TimetableBloc, TimetableState>(
      '沒有指定出發時間時以 null 的 after 查詢',
      build: buildBloc,
      setUp: () {
        when(anyQuery())
            .thenAnswer((_) async => const TrainPage(trains: [], total: 0));
      },
      act: (bloc) => bloc.add(const TimetableEvent.load(
          railwayType: RailwayType.tra,
          origin: '1000', destination: '4400', date: '2026-12-09')),
      verify: (_) {
        verify(mockRepository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: '1000',
          destination: '4400',
          date: '2026-12-09',
          after: null,
          page: 1,
        )).called(1);
      },
    );

    blocTest<TimetableBloc, TimetableState>(
      '班次順序以後端為準，不再依時間篩選或排序',
      build: buildBloc,
      setUp: () {
        when(anyQuery()).thenAnswer((_) async => const TrainPage(
              trains: [
                Train(
                    trainNo: '2',
                    trainTypeName: '區間',
                    departureTime: '09:00',
                    arrivalTime: '09:30',
                    travelTime: '30 分'),
                Train(
                    trainNo: '1',
                    trainTypeName: '區間',
                    departureTime: '07:00',
                    arrivalTime: '07:30',
                    travelTime: '30 分'),
              ],
              total: 2,
            ));
      },
      act: (bloc) => bloc.add(loadEvent),
      expect: () => [
        const TimetableState.loading(),
        isA<TimetableLoaded>().having(
            (s) => s.paging.items?.map((t) => t.trainNo), 'trainNo', ['2', '1']),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '後端回 200 且沒有班次時顯示無班次',
      build: buildBloc,
      setUp: () {
        when(anyQuery())
            .thenAnswer((_) async => const TrainPage(trains: [], total: 0));
      },
      act: (bloc) => bloc.add(loadEvent),
      expect: () => [
        const TimetableState.loading(),
        const TimetableState.empty(),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '這天的時刻表尚未提供時，與無班次分開',
      build: buildBloc,
      setUp: () {
        when(anyQuery()).thenThrow(const TimetableDateUnavailableException());
      },
      act: (bloc) => bloc.add(loadEvent),
      expect: () => [
        const TimetableState.loading(),
        const TimetableState.unavailable(),
      ],
    );

    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.sendTimeout,
    ]) {
      blocTest<TimetableBloc, TimetableState>(
        '$type 時顯示連線逾時',
        build: buildBloc,
        setUp: () {
          when(anyQuery()).thenThrow(
              DioException(requestOptions: RequestOptions(path: ''), type: type));
        },
        act: (bloc) => bloc.add(loadEvent),
        expect: () => [
          const TimetableState.loading(),
          const TimetableState.error('連線逾時，請檢查網路後重試'),
        ],
      );
    }

    blocTest<TimetableBloc, TimetableState>(
      '頻率超限時顯示頻率超限的訊息',
      build: buildBloc,
      setUp: () {
        when(anyQuery()).thenThrow(DioException(
          requestOptions: RequestOptions(path: ''),
          response: Response(
              requestOptions: RequestOptions(path: ''), statusCode: 429),
          type: DioExceptionType.badResponse,
          message: 'API 請求頻率超限，請稍後再試',
        ));
      },
      act: (bloc) => bloc.add(loadEvent),
      expect: () => [
        const TimetableState.loading(),
        const TimetableState.error('API 請求頻率超限，請稍後再試'),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '重試時以同樣的條件重新查第一頁',
      build: buildBloc,
      setUp: () {
        var calls = 0;
        when(anyQuery()).thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw DioException(
              requestOptions: RequestOptions(path: ''),
              type: DioExceptionType.connectionTimeout,
            );
          }
          return const TrainPage(trains: tTrains, total: 1);
        });
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.retry());
      },
      expect: () => [
        const TimetableState.loading(),
        const TimetableState.error('連線逾時，請檢查網路後重試'),
        const TimetableState.loading(),
        loaded([tTrains], hasNextPage: false),
      ],
      verify: (_) {
        verify(mockRepository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: '1000',
          destination: '4400',
          date: '2026-12-09',
          after: '08:00',
          page: 1,
        )).called(2);
      },
    );

    blocTest<TimetableBloc, TimetableState>(
      '載入下一頁時以同樣的條件查第 2 頁，班次接在後面',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 3));
        when(pageQuery(2)).thenAnswer(
            (_) async => TrainPage(trains: [train('2')], total: 3));
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
      },
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('1')]], hasNextPage: true),
        loaded([[train('1')]], hasNextPage: true, isLoading: true),
        loaded([[train('1')], [train('2')]], hasNextPage: true),
      ],
      verify: (_) {
        verify(mockRepository.getDailyTimetable(
          railwayType: RailwayType.tra,
          origin: '1000',
          destination: '4400',
          date: '2026-12-09',
          after: '08:00',
          page: 2,
        )).called(1);
      },
    );

    blocTest<TimetableBloc, TimetableState>(
      '已載入的筆數達到 total 時沒有下一頁，載入下一頁不再查詢',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        when(pageQuery(2)).thenAnswer(
            (_) async => TrainPage(trains: [train('2')], total: 2));
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
      },
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('1')]], hasNextPage: true),
        loaded([[train('1')]], hasNextPage: true, isLoading: true),
        loaded([[train('1')], [train('2')]], hasNextPage: false),
      ],
      verify: (_) {
        verify(pageQuery(2)).called(1);
        verifyNever(pageQuery(3));
      },
    );

    blocTest<TimetableBloc, TimetableState>(
      '下一頁頻率超限時保留已載入的班次並記下中文錯誤字樣',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        when(pageQuery(2)).thenThrow(DioException(
          requestOptions: RequestOptions(path: ''),
          response: Response(
              requestOptions: RequestOptions(path: ''), statusCode: 429),
          type: DioExceptionType.badResponse,
          message: 'API 請求頻率超限，請稍後再試',
        ));
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
      },
      skip: 3,
      expect: () => [
        loaded([[train('1')]],
            hasNextPage: true, error: 'API 請求頻率超限，請稍後再試'),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '下一頁失敗時保留已載入的班次並記下錯誤',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        when(pageQuery(2)).thenThrow(timeout);
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
      },
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('1')]], hasNextPage: true),
        loaded([[train('1')]], hasNextPage: true, isLoading: true),
        loaded([[train('1')]],
            hasNextPage: true, error: '連線逾時，請檢查網路後重試'),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '下一頁失敗後再載入下一頁，成功時清掉錯誤並接上班次',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        var calls = 0;
        when(pageQuery(2)).thenAnswer((_) async {
          calls++;
          if (calls == 1) throw timeout;
          return TrainPage(trains: [train('2')], total: 2);
        });
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
      },
      skip: 4,
      expect: () => [
        loaded([[train('1')]], hasNextPage: true, isLoading: true),
        loaded([[train('1')], [train('2')]], hasNextPage: false),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '重新查詢時從第一頁開始，不殘留上一次的班次',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        when(pageQuery(2)).thenAnswer(
            (_) async => TrainPage(trains: [train('2')], total: 2));
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(loadEvent);
      },
      skip: 4,
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('1')]], hasNextPage: true),
      ],
    );

    final stalePage = Completer<TrainPage>();
    blocTest<TimetableBloc, TimetableState>(
      '下一頁載入途中重新查詢時，舊查詢的下一頁結果不接到新查詢上',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        when(pageQuery(2)).thenAnswer((_) => stalePage.future);
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TimetableEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        stalePage.complete(TrainPage(trains: [train('old')], total: 2));
        await Future<void>.delayed(Duration.zero);
      },
      skip: 3,
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('1')]], hasNextPage: true),
      ],
    );

    late Completer<TrainPage> staleFirstPage;
    blocTest<TimetableBloc, TimetableState>(
      '第一頁還沒回來又重新查詢時，先發的那次較晚回來也不蓋掉後發的結果',
      build: buildBloc,
      setUp: () {
        staleFirstPage = Completer<TrainPage>();
        var calls = 0;
        when(pageQuery(1)).thenAnswer((_) {
          calls++;
          return calls == 1
              ? staleFirstPage.future
              : Future.value(TrainPage(trains: [train('new')], total: 1));
        });
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        staleFirstPage.complete(TrainPage(trains: [train('old')], total: 1));
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('new')]], hasNextPage: false),
      ],
    );

    late Completer<TrainPage> staleFailure;
    blocTest<TimetableBloc, TimetableState>(
      '第一頁還沒回來又重新查詢時，先發的那次較晚失敗也不顯示錯誤',
      build: buildBloc,
      setUp: () {
        staleFailure = Completer<TrainPage>();
        var calls = 0;
        when(pageQuery(1)).thenAnswer((_) {
          calls++;
          return calls == 1
              ? staleFailure.future
              : Future.value(TrainPage(trains: [train('new')], total: 1));
        });
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        staleFailure.completeError(timeout);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const TimetableState.loading(),
        loaded([[train('new')]], hasNextPage: false),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '下一頁還在載入時再收到載入下一頁，不重複查同一頁',
      build: buildBloc,
      setUp: () {
        when(pageQuery(1)).thenAnswer(
            (_) async => TrainPage(trains: [train('1')], total: 2));
        when(pageQuery(2)).thenAnswer(
            (_) async => TrainPage(trains: [train('2')], total: 2));
      },
      act: (bloc) async {
        bloc.add(loadEvent);
        await Future<void>.delayed(Duration.zero);
        bloc
          ..add(const TimetableEvent.loadNextPage())
          ..add(const TimetableEvent.loadNextPage());
      },
      skip: 2,
      expect: () => [
        loaded([
          [train('1')]
        ], hasNextPage: true, isLoading: true),
        loaded([
          [train('1')],
          [train('2')]
        ], hasNextPage: false),
      ],
      verify: (_) => verify(pageQuery(2)).called(1),
    );

    blocTest<TimetableBloc, TimetableState>(
      '失敗的例外沒有訊息時顯示連線失敗',
      build: buildBloc,
      setUp: () {
        when(anyQuery()).thenThrow(DioException(
          requestOptions: RequestOptions(path: ''),
          type: DioExceptionType.connectionError,
        ));
      },
      act: (bloc) => bloc.add(loadEvent),
      expect: () => [
        const TimetableState.loading(),
        const TimetableState.error('連線失敗'),
      ],
    );

    blocTest<TimetableBloc, TimetableState>(
      '還沒載入過時，載入下一頁不做任何事',
      build: buildBloc,
      act: (bloc) => bloc.add(const TimetableEvent.loadNextPage()),
      expect: () => <TimetableState>[],
    );

    blocTest<TimetableBloc, TimetableState>(
      '還沒載入過時，重試不做任何事',
      build: buildBloc,
      act: (bloc) => bloc.add(const TimetableEvent.retry()),
      expect: () => <TimetableState>[],
    );
  });
}
