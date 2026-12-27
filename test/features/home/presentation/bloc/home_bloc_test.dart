import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/core/domain/exception/timetable_query_exception.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/home/domain/entity/recent_search.dart';
import 'package:flutter_railway_timetable/features/home/domain/entity/timetable_search.dart';
import 'package:flutter_railway_timetable/features/home/domain/repository/recent_search_repository.dart';
import 'package:flutter_railway_timetable/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_railway_timetable/features/home/presentation/bloc/home_event.dart';
import 'package:flutter_railway_timetable/features/home/presentation/bloc/home_state.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_query.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_selection.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_station.dart';
import 'package:flutter_railway_timetable/features/widget_config/domain/searched_route_recorder.dart';

@GenerateMocks([RecentSearchRepository, TimetableRepository, SearchedRouteRecorder])
import 'home_bloc_test.mocks.dart';

void main() {
  late MockRecentSearchRepository mockRepo;
  late MockTimetableRepository mockTimetableRepo;
  late MockSearchedRouteRecorder mockRecorder;
  late HomeBloc homeBloc;

  // 測試裡的時鐘：2026/04/19 08:30，個別測試可以往後撥。
  late DateTime tNow;

  final tTraStations = [
    const Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
    const Station(stationId: '9000', stationName: '高雄', city: '高雄市'),
  ];
  final tHsrStations = [
    const Station(stationId: '1000', stationName: '臺北'),
    const Station(stationId: '9900', stationName: '左營'),
  ];

  const tTaipei = TransferStation(
    tra: Station(stationId: '1000', stationName: '臺北'),
    hsr: Station(stationId: '1000', stationName: '臺北'),
  );
  // 可以查的一組轉乘選擇
  const tSelection = TransferSelection(
    direction: TransferDirection.traToHsr,
    departure: Station(stationId: '0990', stationName: '松山'),
    transferStation: tTaipei,
    arrival: Station(stationId: '1070', stationName: '左營'),
  );

  setUp(() {
    tNow = DateTime(2026, 4, 19, 8, 30);
    mockRepo = MockRecentSearchRepository();
    mockTimetableRepo = MockTimetableRepository();
    mockRecorder = MockSearchedRouteRecorder();
    when(mockRecorder.record(
      railwayType: anyNamed('railwayType'),
      departure: anyNamed('departure'),
      arrival: anyNamed('arrival'),
    )).thenAnswer((_) async {});
    when(mockRepo.getRecentSearches()).thenAnswer((_) async => []);
    when(mockRepo.getLastStationSelection(any)).thenAnswer((_) async => null);
    when(mockRepo.saveLastStationSelection(
      railwayType: anyNamed('railwayType'),
      departureStation: anyNamed('departureStation'),
      departureStationId: anyNamed('departureStationId'),
      arrivalStation: anyNamed('arrivalStation'),
      arrivalStationId: anyNamed('arrivalStationId'),
    )).thenAnswer((_) async {});
    when(mockTimetableRepo.getStations(RailwayType.tra)).thenAnswer((_) async => tTraStations);
    when(mockTimetableRepo.getStations(RailwayType.hsr)).thenAnswer((_) async => tHsrStations);
    homeBloc = HomeBloc(
      mockRepo,
      mockTimetableRepo,
      mockRecorder,
      now: () => tNow,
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
        mockRepo, mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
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
        mockRepo, mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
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

    test('一開始的日期與時間是當下的', () {
      expect(homeBloc.state.date, '2026/04/19');
      expect(homeBloc.state.time, '08:30');
    });

    blocTest<HomeBloc, HomeState>(
      '首頁出現時，日期與時間沒改過：換成當下的',
      build: () => homeBloc,
      act: (bloc) {
        tNow = DateTime(2026, 4, 20, 9, 5);
        bloc.add(const HomeEvent.shown());
      },
      expect: () => [
        isA<HomeState>()
            .having((s) => s.date, 'date', '2026/04/20')
            .having((s) => s.time, 'time', '09:05'),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      '首頁出現時，只改過日期：日期與時間都保留',
      build: () => homeBloc,
      act: (bloc) {
        bloc.add(const HomeEvent.updateDate('2026/12/31'));
        tNow = DateTime(2026, 4, 20, 9, 5);
        bloc.add(const HomeEvent.shown());
      },
      verify: (bloc) {
        expect(bloc.state.date, '2026/12/31');
        expect(bloc.state.time, '08:30');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '首頁出現時，只改過時間：日期與時間都保留',
      build: () => homeBloc,
      act: (bloc) {
        bloc.add(const HomeEvent.updateTime('18:30'));
        tNow = DateTime(2026, 4, 20, 9, 5);
        bloc.add(const HomeEvent.shown());
      },
      verify: (bloc) {
        expect(bloc.state.date, '2026/04/19');
        expect(bloc.state.time, '18:30');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '首頁出現時，選過但選的是原本的日期與時間：不算改過，換成當下的',
      build: () => homeBloc,
      act: (bloc) {
        bloc.add(const HomeEvent.updateDate('2026/04/19'));
        bloc.add(const HomeEvent.updateTime('08:30'));
        tNow = DateTime(2026, 4, 20, 9, 5);
        bloc.add(const HomeEvent.shown());
      },
      verify: (bloc) {
        expect(bloc.state.date, '2026/04/20');
        expect(bloc.state.time, '09:05');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '停在轉乘時首頁再出現：仍在轉乘，鐵路系統是原本停的高鐵，選過的日期時間不變',
      build: () => homeBloc,
      setUp: () => when(mockRepo.getLastStationSelection(any))
          .thenAnswer((_) async => null),
      act: (bloc) async {
        bloc.add(const HomeEvent.updateDate('2026/12/31'));
        bloc.add(const HomeEvent.updateTime('18:30'));
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        await bloc.stream
            .firstWhere((s) => s.railwayType == RailwayType.hsr);
        bloc.add(const HomeEvent.switchToTransfer());
        tNow = DateTime(2026, 4, 20, 9, 5);
        bloc.add(const HomeEvent.shown());
      },
      verify: (bloc) {
        expect(bloc.state.isTransfer, true);
        expect(bloc.state.railwayType, RailwayType.hsr);
        expect(bloc.state.date, '2026/12/31');
        expect(bloc.state.time, '18:30');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '點高鐵後、上次選的車站還沒讀完就點轉乘：停在轉乘，鐵路系統與車站是高鐵的',
      build: () => homeBloc,
      act: (bloc) async {
        final lastSelection = Completer<Map<String, String>?>();
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) => lastSelection.future);
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HomeEvent.switchToTransfer());
        await Future<void>.delayed(Duration.zero);
        lastSelection.complete(null);
      },
      verify: (bloc) {
        expect(bloc.state.isTransfer, true);
        expect(bloc.state.railwayType, RailwayType.hsr);
        expect(bloc.state.departureStation, '南港');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '連點高鐵再點台鐵、高鐵的車站比較晚讀完：停在後點的台鐵',
      build: () => homeBloc,
      act: (bloc) async {
        final hsrSelection = Completer<Map<String, String>?>();
        final traSelection = Completer<Map<String, String>?>();
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) => hsrSelection.future);
        when(mockRepo.getLastStationSelection('tra'))
            .thenAnswer((_) => traSelection.future);
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.tra));
        await Future<void>.delayed(Duration.zero);
        traSelection.complete({
          'departureStation': '松山',
          'departureStationId': '1020',
          'arrivalStation': '板橋',
          'arrivalStationId': '2000',
        });
        await Future<void>.delayed(Duration.zero);
        hsrSelection.complete(null);
      },
      verify: (bloc) {
        expect(bloc.state.railwayType, RailwayType.tra);
        expect(bloc.state.isTransfer, false);
        // 台鐵那次有套用：車站是台鐵上次選的，不是原本畫面上的。
        expect(bloc.state.departureStation, '松山');
        expect(bloc.state.arrivalStation, '板橋');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '連點高鐵、台鐵再點轉乘、高鐵的車站最晚讀完：停在轉乘，鐵路系統是後點的台鐵',
      build: () => homeBloc,
      act: (bloc) async {
        final hsrSelection = Completer<Map<String, String>?>();
        final traSelection = Completer<Map<String, String>?>();
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) => hsrSelection.future);
        when(mockRepo.getLastStationSelection('tra'))
            .thenAnswer((_) => traSelection.future);
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.tra));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HomeEvent.switchToTransfer());
        await Future<void>.delayed(Duration.zero);
        traSelection.complete(null);
        await Future<void>.delayed(Duration.zero);
        hsrSelection.complete(null);
      },
      verify: (bloc) {
        expect(bloc.state.isTransfer, true);
        expect(bloc.state.railwayType, RailwayType.tra);
      },
    );

    blocTest<HomeBloc, HomeState>(
      '在高鐵停在轉乘時點台鐵：回到台鐵的表單',
      build: () => homeBloc,
      act: (bloc) async {
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        await bloc.stream.firstWhere((s) => s.railwayType == RailwayType.hsr);
        bloc.add(const HomeEvent.switchToTransfer());
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.tra));
      },
      verify: (bloc) {
        expect(bloc.state.isTransfer, false);
        expect(bloc.state.railwayType, RailwayType.tra);
        expect(bloc.state.departureStation, '臺北');
      },
    );

    test('LoadStations 初始化同時載入 TRA + THSR 車站', () async {
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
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
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(
        bloc.state.traStations.map((s) => s.city),
        ['臺北市', '高雄市'],
      );
      await bloc.close();
    });

    test('LoadStations 失敗時 stationsError 是連線失敗的字樣，不帶例外的英文字串', () async {
      when(mockTimetableRepo.getStations(RailwayType.tra)).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.stationsError, '連線失敗，請稍後再試');
      expect(bloc.state.isLoadingStations, false);
      await bloc.close();
    });

    test('LoadStations 逾時時 stationsError 是連線逾時的字樣', () async {
      when(mockTimetableRepo.getStations(RailwayType.tra)).thenThrow(
          const TimetableQueryException(TimetableQueryFailure.timeout));
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.stationsError, '連線逾時，請檢查網路後重試');
      await bloc.close();
    });

    blocTest<HomeBloc, HomeState>(
      '切到高鐵時讀上次選的車站失敗：當成沒選過，換成高鐵的預設路線',
      build: () => homeBloc,
      setUp: () => when(mockRepo.getLastStationSelection('hsr'))
          .thenAnswer((_) async => throw Exception('database is locked')),
      act: (bloc) =>
          bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr)),
      verify: (bloc) {
        expect(bloc.state.railwayType, RailwayType.hsr);
        expect(bloc.state.departureStation, '南港');
        expect(bloc.state.arrivalStation, '左營');
        expect(bloc.state.arrivalStationId, '9900');
      },
    );

    test('一開始讀上次選的車站失敗：當成沒選過，維持預設路線，近期查詢照常載入', () async {
      const search = RecentSearch(
        departureStation: '臺北',
        departureStationId: '1000',
        arrivalStation: '臺中',
        arrivalStationId: '3300',
      );
      when(mockRepo.getRecentSearches()).thenAnswer((_) async => [search]);
      when(mockRepo.getLastStationSelection(any))
          .thenAnswer((_) async => throw Exception('database is locked'));
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.recentSearches, [search]);
      expect(bloc.state.departureStation, '臺北');
      expect(bloc.state.arrivalStation, '高雄');
      await bloc.close();
    });

    test('首頁出現時，上次車站清單載入失敗就重取', () async {
      when(mockTimetableRepo.getStations(RailwayType.tra)).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(mockRepo, mockTimetableRepo, mockRecorder, now: () => tNow);
      await bloc.stream.firstWhere((s) => s.stationsError != null);
      when(mockTimetableRepo.getStations(RailwayType.tra)).thenAnswer((_) async => tTraStations);

      bloc.add(const HomeEvent.shown());
      await bloc.stream.firstWhere((s) => s.traStations.isNotEmpty);

      expect(bloc.state.traStations, tTraStations);
      expect(bloc.state.stationsError, isNull);
      await bloc.close();
    });

    test('首頁出現時，車站清單已經載入就不重取', () async {
      final bloc = HomeBloc(mockRepo, mockTimetableRepo, mockRecorder, now: () => tNow);
      await bloc.stream.firstWhere((s) => s.traStations.isNotEmpty);
      clearInteractions(mockTimetableRepo);

      tNow = DateTime(2026, 4, 20, 9, 5);
      bloc.add(const HomeEvent.shown());
      await bloc.stream.firstWhere((s) => s.date == '2026/04/20');
      await Future<void>.delayed(Duration.zero);

      verifyNever(mockTimetableRepo.getStations(any));
      await bloc.close();
    });

    test('車站清單載入失敗時，台鐵預設路線的代碼是臺北 1000 到高雄 4400', () async {
      when(mockTimetableRepo.getStations(RailwayType.tra)).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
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
      when(mockTimetableRepo.getStations(RailwayType.hsr)).thenThrow(Exception('Network error'));
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
      await bloc.stream.first;
      expect(bloc.state.departureStation, '南港');
      expect(bloc.state.departureStationId, '0990');
      expect(bloc.state.arrivalStation, '左營');
      expect(bloc.state.arrivalStationId, '1070');
      await bloc.close();
    });

    test('車站清單裡只有站名相近的車站時，到達站不會換成那一站', () async {
      when(mockTimetableRepo.getStations(RailwayType.tra)).thenAnswer((_) async => const [
            Station(stationId: '1000', stationName: '臺北'),
            Station(stationId: '4410', stationName: '高雄港'),
          ]);
      final bloc = HomeBloc(
        mockRepo,
        mockTimetableRepo,
        mockRecorder,
        now: () => tNow,
      );
      await Future.delayed(Duration.zero);
      await Future.delayed(Duration.zero);
      expect(bloc.state.arrivalStation, '高雄');
      expect(bloc.state.arrivalStationId, '4400');
      await bloc.close();
    });

    test('這次開 App 還沒查過時，沒有最後一次查詢', () {
      expect(homeBloc.state.lastSearch, isNull);
      expect(homeBloc.state.searchesSubmitted, 0);
    });

    blocTest<HomeBloc, HomeState>(
      '高鐵按下查詢：交出一筆高鐵查詢，日期換成 yyyy-MM-dd，近期查詢存成高鐵',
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
      skip: 1,
      expect: () => [
        isA<HomeState>()
            .having(
              (s) => s.lastSearch,
              'lastSearch',
              const TimetableSearch.singleRailway(
                type: RailwayType.hsr,
                origin: '0990',
                destination: '9900',
                originName: '南港',
                destinationName: '左營',
                date: '2026-04-19',
                time: '08:30',
              ),
            )
            .having((s) => s.searchesSubmitted, 'searchesSubmitted', 1),
      ],
      verify: (_) {
        final captured = verify(mockRepo.saveSearch(captureAny)).captured;
        final saved = captured.last as RecentSearch;
        expect(saved.railwayType, 'hsr');
      },
    );

    blocTest<HomeBloc, HomeState>(
      '同一筆查詢再送一次：仍然算一次送出，頁面才會再換頁',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.saveSearch(any)).thenAnswer((_) async {});
      },
      act: (bloc) {
        bloc.add(const HomeEvent.search());
        bloc.add(const HomeEvent.search());
      },
      expect: () => [
        isA<HomeState>().having((s) => s.searchesSubmitted, 'n', 1),
        isA<HomeState>()
            .having((s) => s.searchesSubmitted, 'n', 2)
            .having((s) => s.lastSearch?.railwayType, 'type', RailwayType.tra),
      ],
    );

    blocTest<HomeBloc, HomeState>(
      '轉乘按下查詢：交出一筆轉乘查詢，日期換成 yyyy-MM-dd，不存進近期查詢',
      build: () => homeBloc,
      act: (bloc) => bloc.add(const HomeEvent.searchTransfer(tSelection)),
      expect: () => [
        isA<HomeState>()
            .having(
              (s) => s.lastSearch,
              'lastSearch',
              const TimetableSearch.transfer(TransferQuery(
                direction: TransferDirection.traToHsr,
                departure: Station(stationId: '0990', stationName: '松山'),
                transferStation: tTaipei,
                arrival: Station(stationId: '1070', stationName: '左營'),
                date: '2026-04-19',
                time: '08:30',
              )),
            )
            .having((s) => s.searchesSubmitted, 'searchesSubmitted', 1),
      ],
      verify: (_) => verifyNever(mockRepo.saveSearch(any)),
    );

    blocTest<HomeBloc, HomeState>(
      '台鐵按下查詢：記下剛查的路線',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.saveSearch(any)).thenAnswer((_) async {});
      },
      act: (bloc) => bloc.add(const HomeEvent.search()),
      verify: (bloc) {
        final recorded = verify(mockRecorder.record(
          railwayType: captureAnyNamed('railwayType'),
          departure: captureAnyNamed('departure'),
          arrival: captureAnyNamed('arrival'),
        )).captured;
        expect(recorded, [
          RailwayType.tra,
          const Station(stationId: '1000', stationName: '臺北'),
          const Station(stationId: '9000', stationName: '高雄'),
        ]);
      },
    );

    blocTest<HomeBloc, HomeState>(
      '高鐵按下查詢：也交出去，要不要重排由記路線的那一頭決定',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.getLastStationSelection('hsr'))
            .thenAnswer((_) async => null);
        when(mockRepo.saveSearch(any)).thenAnswer((_) async {});
      },
      act: (bloc) async {
        bloc.add(const HomeEvent.switchRailwayType(RailwayType.hsr));
        await bloc.stream.firstWhere((s) => s.railwayType == RailwayType.hsr);
        bloc.add(const HomeEvent.search());
      },
      verify: (_) {
        verify(mockRecorder.record(
          railwayType: RailwayType.hsr,
          departure: anyNamed('departure'),
          arrival: anyNamed('arrival'),
        )).called(1);
      },
    );

    blocTest<HomeBloc, HomeState>(
      '記路線還沒做完，查詢照樣送出',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.saveSearch(any)).thenAnswer((_) async {});
        when(mockRecorder.record(
          railwayType: anyNamed('railwayType'),
          departure: anyNamed('departure'),
          arrival: anyNamed('arrival'),
        )).thenAnswer((_) => Completer<void>().future);
      },
      act: (bloc) => bloc.add(const HomeEvent.search()),
      verify: (bloc) => expect(bloc.state.searchesSubmitted, 1),
    );

    blocTest<HomeBloc, HomeState>(
      '轉乘按下查詢：不記路線',
      build: () => homeBloc,
      act: (bloc) => bloc.add(const HomeEvent.searchTransfer(tSelection)),
      verify: (_) => verifyNever(mockRecorder.record(
        railwayType: anyNamed('railwayType'),
        departure: anyNamed('departure'),
        arrival: anyNamed('arrival'),
      )),
    );

    blocTest<HomeBloc, HomeState>(
      '台鐵查完再查轉乘：最後一次查詢只留轉乘那一筆',
      build: () => homeBloc,
      setUp: () {
        when(mockRepo.saveSearch(any)).thenAnswer((_) async {});
      },
      act: (bloc) async {
        bloc.add(const HomeEvent.search());
        // 台鐵那一筆要先存進近期查詢才算送出；旅客要等換頁回來才按得到下一次查詢
        await bloc.stream.firstWhere((s) => s.searchesSubmitted == 1);
        bloc.add(const HomeEvent.searchTransfer(tSelection));
      },
      verify: (bloc) {
        expect(bloc.state.lastSearch, isA<TransferSearch>());
        expect(bloc.state.searchesSubmitted, 2);
      },
    );

    blocTest<HomeBloc, HomeState>(
      '轉乘的那組選擇不能查時，按下查詢什麼都不做',
      build: () => homeBloc,
      act: (bloc) => bloc.add(HomeEvent.searchTransfer(
        tSelection.copyWith(transferStation: null),
      )),
      expect: () => <HomeState>[],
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
