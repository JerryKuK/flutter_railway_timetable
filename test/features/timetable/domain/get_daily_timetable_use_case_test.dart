import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/usecase/get_daily_timetable_use_case.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train_page.dart';

@GenerateMocks([TimetableRepository])
import 'get_daily_timetable_use_case_test.mocks.dart';

void main() {
  late MockTimetableRepository mockRepository;
  late GetDailyTimetableUseCase useCase;

  setUp(() {
    mockRepository = MockTimetableRepository();
    useCase = GetDailyTimetableUseCase(mockRepository);
  });

  group('GetDailyTimetableUseCase', () {
    const tPage = TrainPage(
      trains: [
        Train(
          trainNo: '171',
          trainTypeName: '自強3000',
          departureTime: '08:15',
          arrivalTime: '11:57',
          travelTime: '3 時 42 分',
          fare: 843,
        ),
      ],
      total: 1,
    );

    test('returns page from repository', () async {
      when(mockRepository.getDailyTimetable(
        origin: 'TPE',
        destination: 'KHH',
        date: '2026-04-06',
        after: '08:00',
        page: 1,
      )).thenAnswer((_) async => tPage);

      final result = await useCase(
        origin: 'TPE',
        destination: 'KHH',
        date: '2026-04-06',
        after: '08:00',
        page: 1,
      );

      expect(result, tPage);
    });

    test('propagates exception from repository', () async {
      when(mockRepository.getDailyTimetable(
        origin: anyNamed('origin'),
        destination: anyNamed('destination'),
        date: anyNamed('date'),
        after: anyNamed('after'),
        page: anyNamed('page'),
      )).thenThrow(Exception('error'));

      expect(
        () => useCase(
            origin: 'TPE',
            destination: 'KHH',
            date: '2026-04-06',
            after: null,
            page: 1),
        throwsA(isA<Exception>()),
      );
    });
  });
}
