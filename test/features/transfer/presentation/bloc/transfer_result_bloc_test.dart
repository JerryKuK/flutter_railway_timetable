import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_first_leg.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_page.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_query.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/repository/transfer_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_result_bloc.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_result_event.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_result_state.dart';

@GenerateMocks([TransferRepository])
import 'transfer_result_bloc_test.mocks.dart';

const _taipei = TransferStation(
  tra: Station(stationId: '1000', stationName: '臺北'),
  hsr: Station(stationId: '1000', stationName: '臺北'),
);

const _traToHsr = TransferQuery(
  direction: TransferDirection.traToHsr,
  departure: Station(stationId: '0990', stationName: '松山'),
  transferStation: _taipei,
  arrival: Station(stationId: '1070', stationName: '左營'),
  date: '2026-12-09',
  time: '08:00',
);

const _hsrToTra = TransferQuery(
  direction: TransferDirection.hsrToTra,
  departure: Station(stationId: '1070', stationName: '左營'),
  transferStation: _taipei,
  arrival: Station(stationId: '0990', stationName: '松山'),
  date: '2026-12-09',
  time: '08:00',
);

Train _train(String no) => Train(
      trainNo: no,
      trainTypeName: '區間',
      departureTime: '08:15',
      arrivalTime: '08:23',
      travelTime: '8 分',
    );

/// 接得上一班第二段的第一段。
TransferFirstLeg _firstLeg(String no) => TransferFirstLeg(
      train: _train(no),
      secondLegs: [
        TransferSecondLeg(train: _train('${no}2'), transferMinutes: 12),
      ],
    );

/// 接不上任何第二段的第一段。
TransferFirstLeg _deadEnd(String no) =>
    TransferFirstLeg(train: _train(no), secondLegs: const []);

TransferResultState _loaded(List<TransferFirstLeg> firstLegs,
        {bool hasNextPage = false, required int? expandedIndex}) =>
    TransferResultState.loaded(
      PagingState<int, TransferFirstLeg>(
        pages: [firstLegs],
        keys: const [1],
        hasNextPage: hasNextPage,
      ),
      expandedIndex: expandedIndex,
    );

void main() {
  late MockTransferRepository mockRepository;

  setUp(() => mockRepository = MockTransferRepository());

  TransferResultBloc buildBloc() => TransferResultBloc(mockRepository);

  Future<TransferPage> anyQuery() =>
      mockRepository.getTransferTimetable(any, page: anyNamed('page'));

  void stubPage(List<TransferFirstLeg> firstLegs, {int? total}) {
    when(anyQuery()).thenAnswer((_) async => TransferPage(
        firstLegs: firstLegs, total: total ?? firstLegs.length));
  }

  group('載入第一頁', () {
    for (final query in [_traToHsr, _hsrToTra]) {
      blocTest<TransferResultBloc, TransferResultState>(
        '${query.direction.label}：查第一頁，第一個第一段是展開的',
        build: buildBloc,
        setUp: () => when(mockRepository.getTransferTimetable(query, page: 1))
            .thenAnswer((_) async => TransferPage(
                firstLegs: [_firstLeg('1'), _firstLeg('2')], total: 23)),
        act: (bloc) => bloc.add(TransferResultEvent.load(query)),
        expect: () => [
          const TransferResultState.loading(),
          _loaded([_firstLeg('1'), _firstLeg('2')],
              hasNextPage: true, expandedIndex: 0),
        ],
      );
    }

    blocTest<TransferResultBloc, TransferResultState>(
      '第一個第一段沒有第二段時，都不展開',
      build: buildBloc,
      setUp: () => stubPage([_deadEnd('1'), _firstLeg('2')]),
      act: (bloc) => bloc.add(const TransferResultEvent.load(_traToHsr)),
      expect: () => [
        const TransferResultState.loading(),
        _loaded([_deadEnd('1'), _firstLeg('2')], expandedIndex: null),
      ],
    );

    blocTest<TransferResultBloc, TransferResultState>(
      '第一頁沒有第一段時是空的狀態',
      build: buildBloc,
      setUp: () => stubPage([]),
      act: (bloc) => bloc.add(const TransferResultEvent.load(_traToHsr)),
      expect: () => [
        const TransferResultState.loading(),
        const TransferResultState.empty(),
      ],
    );

    blocTest<TransferResultBloc, TransferResultState>(
      '後端沒有那天的資料時是尚未提供的狀態',
      build: buildBloc,
      setUp: () => when(anyQuery())
          .thenThrow(const TimetableDateUnavailableException()),
      act: (bloc) => bloc.add(const TransferResultEvent.load(_traToHsr)),
      expect: () => [
        const TransferResultState.loading(),
        const TransferResultState.unavailable(),
      ],
    );

    blocTest<TransferResultBloc, TransferResultState>(
      '失敗後重試，以同樣的條件重新載入第一頁',
      build: buildBloc,
      setUp: () {
        var calls = 0;
        when(mockRepository.getTransferTimetable(_hsrToTra, page: 1))
            .thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw DioException(
              requestOptions: RequestOptions(path: ''),
              type: DioExceptionType.connectionTimeout,
            );
          }
          return TransferPage(firstLegs: [_firstLeg('1')], total: 1);
        });
      },
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_hsrToTra));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.retry());
      },
      expect: () => [
        const TransferResultState.loading(),
        const TransferResultState.error('連線逾時，請檢查網路後重試'),
        const TransferResultState.loading(),
        _loaded([_firstLeg('1')], expandedIndex: 0),
      ],
    );

    late Completer<TransferPage> staleFirstPage;
    blocTest<TransferResultBloc, TransferResultState>(
      '第一頁還沒回來又重新查詢時，先發的那次較晚回來也不蓋掉後發的結果',
      build: buildBloc,
      setUp: () {
        staleFirstPage = Completer<TransferPage>();
        when(mockRepository.getTransferTimetable(_traToHsr, page: 1))
            .thenAnswer((_) => staleFirstPage.future);
        when(mockRepository.getTransferTimetable(_hsrToTra, page: 1))
            .thenAnswer((_) async =>
                TransferPage(firstLegs: [_firstLeg('new')], total: 1));
      },
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.load(_hsrToTra));
        await Future<void>.delayed(Duration.zero);
        staleFirstPage
            .complete(TransferPage(firstLegs: [_firstLeg('old')], total: 1));
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const TransferResultState.loading(),
        _loaded([_firstLeg('new')], expandedIndex: 0),
      ],
    );

    late Completer<TransferPage> staleFailure;
    blocTest<TransferResultBloc, TransferResultState>(
      '第一頁還沒回來又重新查詢時，先發的那次較晚失敗也不顯示錯誤',
      build: buildBloc,
      setUp: () {
        staleFailure = Completer<TransferPage>();
        when(mockRepository.getTransferTimetable(_traToHsr, page: 1))
            .thenAnswer((_) => staleFailure.future);
        when(mockRepository.getTransferTimetable(_hsrToTra, page: 1))
            .thenAnswer((_) async =>
                TransferPage(firstLegs: [_firstLeg('new')], total: 1));
      },
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.load(_hsrToTra));
        await Future<void>.delayed(Duration.zero);
        staleFailure.completeError(Exception('斷線'));
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const TransferResultState.loading(),
        _loaded([_firstLeg('new')], expandedIndex: 0),
      ],
    );
  });

  group('載入下一頁', () {
    blocTest<TransferResultBloc, TransferResultState>(
      '新的第一段接在後面，全部載完後不再載，展開的那個不變',
      build: buildBloc,
      setUp: () {
        when(mockRepository.getTransferTimetable(_traToHsr, page: 1))
            .thenAnswer((_) async => TransferPage(
                firstLegs: [_firstLeg('1'), _firstLeg('2')], total: 3));
        when(mockRepository.getTransferTimetable(_traToHsr, page: 2))
            .thenAnswer((_) async =>
                TransferPage(firstLegs: [_firstLeg('3')], total: 3));
      },
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.loadNextPage());
      },
      skip: 2,
      expect: () => [
        TransferResultState.loaded(
          PagingState<int, TransferFirstLeg>(
            pages: [
              [_firstLeg('1'), _firstLeg('2')],
            ],
            keys: const [1],
            isLoading: true,
          ),
          expandedIndex: 0,
        ),
        TransferResultState.loaded(
          PagingState<int, TransferFirstLeg>(
            pages: [
              [_firstLeg('1'), _firstLeg('2')],
              [_firstLeg('3')],
            ],
            keys: const [1, 2],
            hasNextPage: false,
          ),
          expandedIndex: 0,
        ),
      ],
      verify: (_) =>
          verifyNever(mockRepository.getTransferTimetable(any, page: 3)),
    );

    blocTest<TransferResultBloc, TransferResultState>(
      '失敗時保留已載入的第一段並記下錯誤，再載入一次成功後接上',
      build: buildBloc,
      setUp: () {
        when(mockRepository.getTransferTimetable(_traToHsr, page: 1))
            .thenAnswer((_) async =>
                TransferPage(firstLegs: [_firstLeg('1')], total: 2));
        var calls = 0;
        when(mockRepository.getTransferTimetable(_traToHsr, page: 2))
            .thenAnswer((_) async {
          calls++;
          if (calls == 1) {
            throw DioException(
              requestOptions: RequestOptions(path: ''),
              type: DioExceptionType.connectionTimeout,
            );
          }
          return TransferPage(firstLegs: [_firstLeg('2')], total: 2);
        });
      },
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.loadNextPage());
      },
      skip: 3,
      expect: () => [
        TransferResultState.loaded(
          PagingState<int, TransferFirstLeg>(
            pages: [
              [_firstLeg('1')],
            ],
            keys: const [1],
            error: '連線逾時，請檢查網路後重試',
          ),
          expandedIndex: 0,
        ),
        TransferResultState.loaded(
          PagingState<int, TransferFirstLeg>(
            pages: [
              [_firstLeg('1')],
            ],
            keys: const [1],
            isLoading: true,
          ),
          expandedIndex: 0,
        ),
        TransferResultState.loaded(
          PagingState<int, TransferFirstLeg>(
            pages: [
              [_firstLeg('1')],
              [_firstLeg('2')],
            ],
            keys: const [1, 2],
            hasNextPage: false,
          ),
          expandedIndex: 0,
        ),
      ],
    );

    for (final fails in [false, true]) {
      late Completer<TransferPage> nextPage;
      blocTest<TransferResultBloc, TransferResultState>(
        '載入期間展開另一個，${fails ? '失敗' : '成功'}後仍是旅客展開的那個',
        build: buildBloc,
        setUp: () {
          nextPage = Completer<TransferPage>();
          when(mockRepository.getTransferTimetable(_traToHsr, page: 1))
              .thenAnswer((_) async => TransferPage(
                  firstLegs: [_firstLeg('1'), _firstLeg('2')], total: 3));
          when(mockRepository.getTransferTimetable(_traToHsr, page: 2))
              .thenAnswer((_) => nextPage.future);
        },
        act: (bloc) async {
          bloc.add(const TransferResultEvent.load(_traToHsr));
          await Future<void>.delayed(Duration.zero);
          bloc.add(const TransferResultEvent.loadNextPage());
          await Future<void>.delayed(Duration.zero);
          bloc.add(const TransferResultEvent.toggleFirstLeg(1));
          await Future<void>.delayed(Duration.zero);
          if (fails) {
            nextPage.completeError(Exception('連線失敗'));
          } else {
            nextPage.complete(
                TransferPage(firstLegs: [_firstLeg('3')], total: 3));
          }
        },
        skip: 4,
        expect: () => [
          isA<TransferResultLoaded>()
              .having((s) => s.expandedIndex, 'expandedIndex', 1)
              .having((s) => s.paging.isLoading, 'isLoading', false)
              .having((s) => s.paging.items!.length, '筆數', fails ? 2 : 3),
        ],
      );
    }

    final stalePage = Completer<TransferPage>();
    blocTest<TransferResultBloc, TransferResultState>(
      '載入期間重新查詢時，舊查詢的下一頁不接到新查詢上',
      build: buildBloc,
      setUp: () {
        when(mockRepository.getTransferTimetable(any, page: 1)).thenAnswer(
            (_) async => TransferPage(firstLegs: [_firstLeg('1')], total: 2));
        when(mockRepository.getTransferTimetable(_traToHsr, page: 2))
            .thenAnswer((_) => stalePage.future);
      },
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.loadNextPage());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.load(_hsrToTra));
        await Future<void>.delayed(Duration.zero);
        stalePage.complete(
            TransferPage(firstLegs: [_firstLeg('old')], total: 2));
      },
      skip: 3,
      expect: () => [
        const TransferResultState.loading(),
        _loaded([_firstLeg('1')], hasNextPage: true, expandedIndex: 0),
      ],
    );
  });

  blocTest<TransferResultBloc, TransferResultState>(
    '還沒查過時，重試與載入下一頁都不做任何事',
    build: buildBloc,
    act: (bloc) => bloc
      ..add(const TransferResultEvent.retry())
      ..add(const TransferResultEvent.loadNextPage()),
    expect: () => <TransferResultState>[],
    verify: (_) => verifyZeroInteractions(mockRepository),
  );

  group('展開與收起', () {
    blocTest<TransferResultBloc, TransferResultState>(
      '展開另一個會收起原本那個，點已展開的那個會收起',
      build: buildBloc,
      setUp: () => stubPage([_firstLeg('1'), _firstLeg('2')]),
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.toggleFirstLeg(1));
        bloc.add(const TransferResultEvent.toggleFirstLeg(1));
      },
      skip: 1,
      expect: () => [
        _loaded([_firstLeg('1'), _firstLeg('2')], expandedIndex: 0),
        _loaded([_firstLeg('1'), _firstLeg('2')], expandedIndex: 1),
        _loaded([_firstLeg('1'), _firstLeg('2')], expandedIndex: null),
      ],
    );

    blocTest<TransferResultBloc, TransferResultState>(
      '沒有第二段的第一段不能展開，原本展開的那個不變',
      build: buildBloc,
      setUp: () => stubPage([_firstLeg('1'), _deadEnd('2')]),
      act: (bloc) async {
        bloc.add(const TransferResultEvent.load(_traToHsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TransferResultEvent.toggleFirstLeg(1));
      },
      skip: 1,
      expect: () => [
        _loaded([_firstLeg('1'), _deadEnd('2')], expandedIndex: 0),
      ],
    );
  });
}
