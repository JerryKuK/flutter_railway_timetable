import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/home/domain/entity/recent_search.dart';
import 'package:flutter_railway_timetable/features/home/domain/repository/recent_search_repository.dart';
import 'package:flutter_railway_timetable/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_railway_timetable/features/home/presentation/bloc/home_event.dart';
import 'package:flutter_railway_timetable/features/home/presentation/bloc/home_state.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart';

@GenerateMocks([RecentSearchRepository, TimetableRepository])
import 'home_bloc_test.mocks.dart';

void main() {
  late MockRecentSearchRepository mockRepo;
  late MockTimetableRepository mockTraRepo;
  late MockTimetableRepository mockHsrRepo;
  late HomeBloc homeBloc;

  final tDate = '2026/04/19';
  final tTime = '08:30';

  final tTraStations = [
    const Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
    const Station(stationId: '9000', stationName: '高雄', city: '高雄市'),
  ];
  final tHsrStations = [
    const Station(stationId: '1000', stationName: '臺北'),
    const Station(stationId: '9900', stationName: '左營'),
  ];

  setUp(() {
    mockRepo = MockRecentSearchRepository();
    mockTraRepo = MockTimetableRepository();
    mockHsrRepo = MockTimetableRepository();
    when(mockRepo.getRecentSearches()).thenAnswer((_) async => []);
    when(mockRepo.getLastStationSelection(any)).thenAnswer((_) async => null);
    when(mockRepo.saveLastStationSelection(
      railwayType: anyNamed('railwayType'),
      departureStation: anyNamed('departureStation'),
      departureStationId: anyNamed('departureStationId'),
      arrivalStation: anyNamed('arrivalStation'),
      arrivalStationId: anyNamed('arrivalStationId'),
    )).thenAnswer((_) async {});
    when(mockTraRepo.getStations()).thenAnswer((_) async => tTraStations);
    when(mockHsrRepo.getStations()).thenAnswer((_) async => tHsrStations);
    homeBloc = HomeBloc(
      mockRepo,
      mockTraRepo,
      mockHsrRepo,
      initialDate: tDate,
      initialTime: tTime,
    );
  });

  tearDown(() => homeBloc.close());

  group('HomeBloc', () {
    test('initial state has default TRA stations', () {
      expect(homeBloc.state.departureStation, '臺北');
      expect(homeBloc.state.arrivalStation, '高雄');
      expect(homeBloc.state.railwayType, RailwayType.tra);
    });

    test('init loads last station selection from DB when available', () async {
      when(mockRepo.getLastStationSelection('tra')).thenAnswer((_) async => {
        'departureStation': '松山',
        'departureStationId': '1020',
        'arrivalStation': '板橋',
        'arrivalStationId': '2000',
      });
      final bloc = HomeBloc(
        mockRepo, mockTraRepo, mockHsrRepo,
        initialDate: tDate, initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      expect(bloc.state.departureStation, '松山');
      expect(bloc.state.departureStationId, '1020');
      expect(bloc.state.arrivalStation, '板橋');
      expect(bloc.state.arrivalStationId, '2000');
      await bloc.close();
    });

    test('init uses hardcoded defaults when DB has no last selection', () async {
      when(mockRepo.getLastStationSelection(any)).thenAnswer((_) async => null);
      final bloc = HomeBloc(
        mockRepo, mockTraRepo, mockHsrRepo,
        initialDate: tDate, initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      expect(bloc.state.departureStation, '臺北');
      expect(bloc.state.arrivalStation, '高雄');
      await bloc.close();
    });

    blocTest<HomeBloc, HomeState>(
      'SwapStations swaps departure and arrival',
      build: () => homeBloc,
      act: (bloc) => bloc.add(const HomeEvent.swapStations()),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.departureStation, 'departure', '高雄')
            .having((s) => s.arrivalStation, 'arrival', '臺北'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'SwapStations persists swapped selection to DB',
      build: () => homeBloc,
      act: (bloc) => bloc.add(const HomeEvent.swapStations()),
      verify: (_) {
        verify(mockRepo.saveLastStationSelection(
          railwayType: 'tra',
          departureStation: anyNamed('departureStation'),
          departureStationId: anyNamed('departureStationId'),
          arrivalStation: anyNamed('arrivalStation'),
          arrivalStationId: anyNamed('arrivalStationId'),
        )).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      'SwitchRailwayType saves current selection before switching',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) async => null);
      },
      act: (bloc) =>
          bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr)),
      verify: (_) {
        verify(mockRepo.saveLastStationSelection(
          railwayType: 'tra',
          departureStation: anyNamed('departureStation'),
          departureStationId: anyNamed('departureStationId'),
          arrivalStation: anyNamed('arrivalStation'),
          arrivalStationId: anyNamed('arrivalStationId'),
        )).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      'SwitchRailwayType 切換至高鐵時更新 railwayType 並使用預設站點（無歷史）',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) async => null);
      },
      act: (bloc) =>
          bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr)),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.railwayType, 'railwayType', RailwayType.hsr)
            .having((s) => s.departureStation, 'departure', '南港')
            .having((s) => s.departureStationId, 'depId', '0990')
            .having((s) => s.arrivalStation, 'arrival', '左營')
            .having((s) => s.arrivalStationId, 'arrId', '9900'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'SwitchRailwayType 切換至高鐵時載入 DB 歷史站台',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr')).thenAnswer((_) async => {
          'departureStation': '台中',
          'departureStationId': '5000',
          'arrivalStation': '新竹',
          'arrivalStationId': '3500',
        });
      },
      act: (bloc) =>
          bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr)),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.railwayType, 'railwayType', RailwayType.hsr)
            .having((s) => s.departureStation, 'departure', '台中')
            .having((s) => s.arrivalStation, 'arrival', '新竹'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'SwitchRailwayType 切換回台鐵',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) async => null);
        when(mockRepo.getLastStationSelection('tra'))
            .thenAnswer((_) async => null);
      },
      act: (bloc) async {
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.tra));
      },
      expect: () => [
        isA<HomeState>().having((s) => s.railwayType, 'r', RailwayType.hsr),
        isA<HomeState>()
            .having((s) => s.railwayType, 'railwayType', RailwayType.tra)
            .having((s) => s.departureStation, 'departure', '臺北')
            .having((s) => s.arrivalStationId, 'arrId', '9000'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'SwitchToTransfer 切到轉乘，鐵路系統與車站不變',
      build: () => homeBloc,
      act: (bloc) => bloc.add(const HomeEvent.switchToTransfer()),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.isTransfer, 'isTransfer', true)
            .having((s) => s.railwayType, 'railwayType', RailwayType.tra)
            .having((s) => s.departureStation, 'departure', '臺北')
            .having((s) => s.arrivalStation, 'arrival', '高雄'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      '從轉乘切回高鐵時離開轉乘，帶回高鐵原本記住的車站',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr')).thenAnswer((_) async => {
          'departureStation': '台中',
          'departureStationId': '1040',
          'arrivalStation': '新竹',
          'arrivalStationId': '1030',
        });
      },
      act: (bloc) {
        bloc.add(const HomeEvent.switchToTransfer());
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
      },
      skip: 1,
      expect: () => [
        isA<HomeState>()
            .having((s) => s.isTransfer, 'isTransfer', false)
            .having((s) => s.railwayType, 'railwayType', RailwayType.hsr)
            .having((s) => s.departureStation, 'departure', '台中')
            .having((s) => s.arrivalStation, 'arrival', '新竹'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      '這次開 App 停在轉乘時，回首頁仍在轉乘，鐵路系統是原本停的高鐵',
      build: () => HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
        initialRailwayType: RailwayType.hsr,
        initialIsTransfer: true,
      ),
      verify: (bloc) {
        expect(bloc.state.isTransfer, true);
        expect(bloc.state.railwayType, RailwayType.hsr);
        expect(bloc.state.hsrStations, tHsrStations);
      },
    );

    blocTest<HomeBloc, HomeState>(
      '這次開 App 選過日期或時間時，回首頁是選過的那一組，切換三格都不變',
      build: () => HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
        pickedDateTime: (date: '2026/12/31', time: '18:30'),
      ),
      setUp: () => when(mockRepo.getLastStationSelection(any))
          .thenAnswer((_) async => null),
      act: (bloc) {
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        bloc.add(const HomeEvent.switchToTransfer());
      },
      verify: (bloc) {
        expect(bloc.state.isTransfer, true);
        expect(bloc.state.date, '2026/12/31');
        expect(bloc.state.time, '18:30');
      },
    );

    test('LoadStations 初始化同時載入 TRA + THSR 車站', () async {
      final bloc = HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.traStations.length, 2);
      expect(bloc.state.hsrStations.length, 2);
      expect(bloc.state.isLoadingStations, false);
      await bloc.close();
    });

    test('LoadStations 後台鐵車站帶著縣市', () async {
      final bloc = HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(
        bloc.state.traStations.map((s) => s.city),
        ['臺北市', '高雄市'],
      );
      await bloc.close();
    });

    test('LoadStations 失敗時設定 stationsError', () async {
      when(mockTraRepo.getStations()).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.stationsError, isNotNull);
      expect(bloc.state.isLoadingStations, false);
      await bloc.close();
    });

    test('車站清單載入失敗時，台鐵預設路線的代碼是臺北 1000 到高雄 4400', () async {
      when(mockTraRepo.getStations()).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.departureStation, '臺北');
      expect(bloc.state.departureStationId, '1000');
      expect(bloc.state.arrivalStation, '高雄');
      expect(bloc.state.arrivalStationId, '4400');
      await bloc.close();
    });

    test('車站清單載入失敗時，高鐵預設路線的代碼是南港 0990 到左營 1070', () async {
      when(mockHsrRepo.getStations()).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
        initialRailwayType: RailwayType.hsr,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.departureStation, '南港');
      expect(bloc.state.departureStationId, '0990');
      expect(bloc.state.arrivalStation, '左營');
      expect(bloc.state.arrivalStationId, '1070');
      await bloc.close();
    });

    test('車站清單裡只有站名相近的車站時，到達站不會換成那一站', () async {
      when(mockTraRepo.getStations()).thenAnswer((_) async => const [
            Station(stationId: '1000', stationName: '臺北'),
            Station(stationId: '4410', stationName: '高雄港'),
          ]);
      final bloc = HomeBloc(
        mockRepo,
        mockTraRepo,
        mockHsrRepo,
        initialDate: tDate,
        initialTime: tTime,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.arrivalStation, '高雄');
      expect(bloc.state.arrivalStationId, '4400');
      await bloc.close();
    });

    blocTest<HomeBloc, HomeState>(
      'Search 高鐵模式時 navigateToTimetable=true 且儲存 railwayType=hsr',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) async => null);
        when(mockRepo.saveSearch(any)).thenAnswer((_) async {});
        when(mockRepo.getRecentSearches()).thenAnswer((_) async => []);
      },
      act: (bloc) async {
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        bloc.add(const HomeEvent.search());
      },
      expect: () => [
        isA<HomeState>().having((s) => s.railwayType, 'r', RailwayType.hsr),
        isA<HomeState>().having((s) => s.navigateToTimetable, 'nav', true),
      ],
      verify: (_) {
        final captured = verify(mockRepo.saveSearch(captureAny)).captured;
        final saved = captured.last as RecentSearch;
        expect(saved.railwayType, 'hsr');
      },
    );

    blocTest<HomeBloc, HomeState>(
      'ClearHistory 台鐵模式只清除台鐵紀錄',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.clearByRailwayType('tra')).thenAnswer((_) async {});
        when(mockRepo.getRecentSearches()).thenAnswer((_) async => []);
      },
      act: (bloc) =>
          bloc.add(const HomeEvent.clearHistory(railwayType: 'tra')),
      verify: (_) {
        verify(mockRepo.clearByRailwayType('tra')).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      'ClearHistory 高鐵模式只清除高鐵紀錄，台鐵紀錄不受影響',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) async => null);
        when(mockRepo.clearByRailwayType('hsr')).thenAnswer((_) async {});
        when(mockRepo.getRecentSearches()).thenAnswer((_) async => []);
      },
      act: (bloc) async {
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        bloc.add(const HomeEvent.clearHistory(railwayType: 'hsr'));
      },
      verify: (_) {
        verify(mockRepo.clearByRailwayType('hsr')).called(1);
        verifyNever(mockRepo.clearByRailwayType('tra'));
      },
    );

    blocTest<HomeBloc, HomeState>(
      'SelectRecentSearch fills in departure and arrival stations',
      build: () => homeBloc,
      act: (bloc) => bloc.add(
        HomeEvent.selectRecentSearch(
          const RecentSearch(
            departureStation: '板橋車站',
            arrivalStation: '高雄車站',
            departureStationId: 'BNQ',
            arrivalStationId: 'KHH',
          ),
        ),
      ),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.departureStation, 'departure', '板橋車站')
            .having((s) => s.arrivalStation, 'arrival', '高雄車站'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      'SelectRecentSearch persists selection to DB',
      build: () => homeBloc,
      act: (bloc) => bloc.add(
        HomeEvent.selectRecentSearch(
          const RecentSearch(
            departureStation: '板橋車站',
            arrivalStation: '高雄車站',
            departureStationId: 'BNQ',
            arrivalStationId: 'KHH',
          ),
        ),
      ),
      verify: (_) {
        verify(mockRepo.saveLastStationSelection(
          railwayType: anyNamed('railwayType'),
          departureStation: anyNamed('departureStation'),
          departureStationId: anyNamed('departureStationId'),
          arrivalStation: anyNamed('arrivalStation'),
          arrivalStationId: anyNamed('arrivalStationId'),
        )).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      'SelectDepartureStation 更新出發站並儲存至 DB',
      build: () => homeBloc,
      act: (bloc) => bloc.add(
        HomeEvent.selectDepartureStation(
          const Station(stationId: '2000', stationName: '松山', city: '臺北市'),
        ),
      ),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.departureStation, 'departure', '松山')
            .having((s) => s.departureStationId, 'departureId', '2000'),
      ],
      verify: (_) {
        verify(mockRepo.saveLastStationSelection(
          railwayType: anyNamed('railwayType'),
          departureStation: anyNamed('departureStation'),
          departureStationId: anyNamed('departureStationId'),
          arrivalStation: anyNamed('arrivalStation'),
          arrivalStationId: anyNamed('arrivalStationId'),
        )).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      'SelectArrivalStation 更新到達站並儲存至 DB',
      build: () => homeBloc,
      act: (bloc) => bloc.add(
        HomeEvent.selectArrivalStation(
          const Station(stationId: '3000', stationName: '板橋', city: '新北市'),
        ),
      ),
      expect: () => [
        isA<HomeState>()
            .having((s) => s.arrivalStation, 'arrival', '板橋')
            .having((s) => s.arrivalStationId, 'arrivalId', '3000'),
      ],
      verify: (_) {
        verify(mockRepo.saveLastStationSelection(
          railwayType: anyNamed('railwayType'),
          departureStation: anyNamed('departureStation'),
          departureStationId: anyNamed('departureStationId'),
          arrivalStation: anyNamed('arrivalStation'),
          arrivalStationId: anyNamed('arrivalStationId'),
        )).called(1);
      },
    );
  });
}
