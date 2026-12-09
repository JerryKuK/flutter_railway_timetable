import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train_page.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/usecase/get_daily_timetable_use_case.dart';
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_bloc.dart';
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_event.dart';
import 'package:flutter_railway_timetable/features/timetable/presentation/bloc/timetable_state.dart';

@GenerateMocks([TimetableRepository])
import 'timetable_bloc_test.mocks.dart';

void main() {
  late MockTimetableRepository mockRepository;

  const loadEvent = TimetableEvent.load(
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
        origin: anyNamed('origin'),
        destination: anyNamed('destination'),
        date: anyNamed('date'),
        after: anyNamed('after'),
        page: anyNamed('page'),
      );

  TimetableBloc buildBloc() =>
      TimetableBloc(GetDailyTimetableUseCase(mockRepository));

  setUp(() {
    mockRepository = MockTimetableRepository();
  });

  group('TimetableBloc', () {
    blocTest<TimetableBloc, TimetableState>(
      '載入時以出發時間為 after 查第一頁，顯示後端回的班次',
      build: buildBloc,
      setUp: () {
        when(mockRepository.getDailyTimetable(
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
        const TimetableState.loaded(tTrains),
      ],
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
            (s) => s.trains.map((t) => t.trainNo), 'trainNo', ['2', '1']),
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
        const TimetableState.loaded(tTrains),
      ],
      verify: (_) {
        verify(mockRepository.getDailyTimetable(
          origin: '1000',
          destination: '4400',
          date: '2026-12-09',
          after: '08:00',
          page: 1,
        )).called(2);
      },
    );

    blocTest<TimetableBloc, TimetableState>(
      '還沒載入過時，重試不做任何事',
      build: buildBloc,
      act: (bloc) => bloc.add(const TimetableEvent.retry()),
      expect: () => <TimetableState>[],
    );
  });
}
