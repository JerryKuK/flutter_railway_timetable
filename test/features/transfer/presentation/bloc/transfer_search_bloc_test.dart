import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_memory.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_selection.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/repository/transfer_memory_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/repository/transfer_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_search_bloc.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_search_event.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_search_state.dart';

@GenerateMocks([TransferRepository, TransferMemoryRepository])
import 'transfer_search_bloc_test.mocks.dart';

const _nangang = TransferStation(
  tra: Station(stationId: '0980', stationName: '南港'),
  hsr: Station(stationId: '0990', stationName: '南港'),
);
const _taipei = TransferStation(
  tra: Station(stationId: '1000', stationName: '台北'),
  hsr: Station(stationId: '1000', stationName: '台北'),
);
const _banqiao = TransferStation(
  tra: Station(stationId: '1020', stationName: '板橋'),
  hsr: Station(stationId: '1010', stationName: '板橋'),
);
const _liujia = TransferStation(
  tra: Station(stationId: '1194', stationName: '六家'),
  hsr: Station(stationId: '1030', stationName: '新竹'),
);

const _traStations = [
  Station(stationId: '0990', stationName: '松山', city: '臺北市'),
  Station(stationId: '1000', stationName: '臺北', city: '臺北市'),
  Station(stationId: '1020', stationName: '板橋', city: '新北市'),
];
const _hsrStations = [
  Station(stationId: '1000', stationName: '臺北'),
  Station(stationId: '1070', stationName: '左營'),
];

const _remembered = TransferMemory(
  direction: TransferDirection.hsrToTra,
  departure: Station(stationId: '1070', stationName: '左營'),
  transferTraStationId: '1194',
  transferHsrStationId: '1030',
  arrival: Station(stationId: '1020', stationName: '板橋'),
);

/// 轉乘站與車站清單都載入好的 BLoC。
Future<void> _ready(TransferSearchBloc bloc) async {
  bloc.add(const TransferSearchEvent.stationsLoaded(
    traStations: _traStations,
    hsrStations: _hsrStations,
  ));
  await bloc.stream.firstWhere((s) =>
      s.transferStationsStatus == TransferStationsStatus.loaded &&
      s.selection.departure.stationId.isNotEmpty);
}

void main() {
  late MockTransferRepository mockRepo;
  late MockTransferMemoryRepository mockMemoryRepo;

  setUp(() {
    mockRepo = MockTransferRepository();
    when(mockRepo.getTransferStations())
        .thenAnswer((_) async => [_nangang, _taipei, _liujia]);
    mockMemoryRepo = MockTransferMemoryRepository();
    when(mockMemoryRepo.getLastSelection()).thenAnswer((_) async => null);
    when(mockMemoryRepo.saveLastSelection(any)).thenAnswer((_) async {});
  });

  group('TransferSearchBloc', () {
    test('一開始是台鐵轉乘高鐵、松山到左營，轉乘站清單載入中', () async {
      final bloc = TransferSearchBloc(mockRepo, mockMemoryRepo);

      expect(bloc.state.selection.direction, TransferDirection.traToHsr);
      expect(bloc.state.selection.departure.stationName, '松山');
      expect(bloc.state.selection.arrival.stationName, '左營');
      expect(bloc.state.selection.transferStation, isNull);
      expect(
          bloc.state.transferStationsStatus, TransferStationsStatus.loading);
      await bloc.close();
    });

    blocTest<TransferSearchBloc, TransferSearchState>(
      '建立後取得轉乘站清單，順序不變，預設選台北 : 台北',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      verify: (bloc) {
        expect(
            bloc.state.transferStationsStatus, TransferStationsStatus.loaded);
        expect(bloc.state.transferStations, [_nangang, _taipei, _liujia]);
        expect(bloc.state.selection.transferStation, _taipei);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '轉乘站清單載入失敗後重試，回到載入中再取得清單',
      setUp: () {
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => throw Exception('Network error'));
      },
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await bloc.stream.firstWhere(
            (s) => s.transferStationsStatus == TransferStationsStatus.failed);
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => [_nangang, _taipei]);
        bloc.add(const TransferSearchEvent.loadTransferStations());
      },
      expect: () => [
        isA<TransferSearchState>().having((s) => s.transferStationsStatus,
            'status', TransferStationsStatus.loading),
        isA<TransferSearchState>()
            .having((s) => s.transferStationsStatus, 'status',
                TransferStationsStatus.failed)
            .having((s) => s.selection.transferStation, 'transferStation', isNull),
        isA<TransferSearchState>().having((s) => s.transferStationsStatus,
            'status', TransferStationsStatus.loading),
        isA<TransferSearchState>()
            .having((s) => s.transferStationsStatus, 'status',
                TransferStationsStatus.loaded)
            .having((s) => s.selection.transferStation, 'transferStation', _taipei),
      ],
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '選轉乘站後換成那一對',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await bloc.stream.firstWhere(
            (s) => s.transferStationsStatus == TransferStationsStatus.loaded);
        bloc.add(const TransferSearchEvent.selectTransferStation(_liujia));
      },
      verify: (bloc) => expect(bloc.state.selection.transferStation, _liujia),
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '車站清單載入後，預設車站的代碼用站名從第一段與第二段的清單對出來',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: _ready,
      verify: (bloc) {
        expect(bloc.state.selection.departure.stationId, '0990');
        expect(bloc.state.selection.arrival.stationId, '1070');
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '選出發站與到達站後更新，站名的「臺」顯示成「台」，再次收到車站清單不會蓋掉',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(
            TransferSearchEvent.selectDepartureStation(_traStations[1]));
        bloc.add(TransferSearchEvent.selectArrivalStation(_hsrStations[0]));
        bloc.add(const TransferSearchEvent.stationsLoaded(
          traStations: _traStations,
          hsrStations: _hsrStations,
        ));
      },
      verify: (bloc) {
        final selection = bloc.state.selection;
        expect(selection.departure.stationId, '1000');
        expect(selection.departure.stationName, '台北');
        expect(selection.arrival.stationId, '1000');
        expect(selection.arrival.stationName, '台北');
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '切換方向後出發站與到達站互換，轉乘站不變',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(const TransferSearchEvent.selectTransferStation(_liujia));
        bloc.add(const TransferSearchEvent.changeDirection(
            TransferDirection.hsrToTra));
      },
      verify: (bloc) {
        final selection = bloc.state.selection;
        expect(selection.direction, TransferDirection.hsrToTra);
        expect(selection.departure,
            const Station(stationId: '1070', stationName: '左營'));
        expect(selection.arrival.stationId, '0990');
        expect(selection.transferStation, _liujia);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '點目前的方向不會把車站互換',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(const TransferSearchEvent.changeDirection(
            TransferDirection.traToHsr));
      },
      verify: (bloc) =>
          expect(bloc.state.selection.departure.stationName, '松山'),
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '車站清單還沒載入就切換方向，載入後代碼仍從對的鐵路系統對出來',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) {
        bloc.add(const TransferSearchEvent.changeDirection(
            TransferDirection.hsrToTra));
        bloc.add(const TransferSearchEvent.stationsLoaded(
          traStations: _traStations,
          hsrStations: _hsrStations,
        ));
      },
      verify: (bloc) {
        expect(bloc.state.selection.departure.stationId, '1070');
        expect(bloc.state.selection.arrival.stationId, '0990');
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '三個車站都選定且不衝突時可以查',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: _ready,
      verify: (bloc) {
        expect(bloc.state.selection.hasStationIds, isTrue);
        expect(bloc.state.selection.canSearch, isTrue);
        expect(bloc.state.selection.searchBlock, isNull);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '出發站是轉乘站第一段那一側的車站時不能查，帶著原因',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(
            TransferSearchEvent.selectDepartureStation(_traStations[1]));
      },
      verify: (bloc) {
        expect(bloc.state.selection.canSearch, isFalse);
        expect(bloc.state.selection.searchBlock,
            TransferSearchBlock.departureIsTransferStation);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '到達站是轉乘站第二段那一側的車站時不能查，帶著原因',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(TransferSearchEvent.selectArrivalStation(_hsrStations[0]));
      },
      verify: (bloc) {
        expect(bloc.state.selection.canSearch, isFalse);
        expect(bloc.state.selection.searchBlock,
            TransferSearchBlock.arrivalIsTransferStation);
      },
    );

    // 台鐵板橋是 1020、高鐵板橋是 1010；高鐵桃園也是 1020
    blocTest<TransferSearchBloc, TransferSearchState>(
      '代碼相同但屬於不同側時可以查',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(const TransferSearchEvent.selectTransferStation(_banqiao));
        bloc.add(
            TransferSearchEvent.selectDepartureStation(_traStations[1]));
        bloc.add(const TransferSearchEvent.selectArrivalStation(
            Station(stationId: '1020', stationName: '桃園')));
      },
      verify: (bloc) => expect(bloc.state.selection.canSearch, isTrue),
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '台鐵臺北到高鐵台北代碼都是 1000，經別的轉乘站時可以查',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await _ready(bloc);
        bloc.add(const TransferSearchEvent.selectTransferStation(_banqiao));
        bloc.add(
            TransferSearchEvent.selectDepartureStation(_traStations[1]));
        bloc.add(TransferSearchEvent.selectArrivalStation(_hsrStations[0]));
      },
      verify: (bloc) => expect(bloc.state.selection.canSearch, isTrue),
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '轉乘站清單還沒取得時不能查，沒有原因',
      setUp: () {
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => throw Exception('Network error'));
      },
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) => bloc.add(const TransferSearchEvent.stationsLoaded(
        traStations: _traStations,
        hsrStations: _hsrStations,
      )),
      verify: (bloc) {
        expect(bloc.state.selection.departure.stationId, '0990');
        expect(bloc.state.selection.canSearch, isFalse);
        expect(bloc.state.selection.searchBlock, isNull);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '車站清單還沒取得、出發站與到達站沒有代碼時不能查',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      verify: (bloc) {
        expect(
            bloc.state.transferStationsStatus, TransferStationsStatus.loaded);
        expect(bloc.state.selection.hasStationIds, isFalse);
        expect(bloc.state.selection.canSearch, isFalse);
      },
    );
  });

  group('帶回記憶', () {
    void expectRemembered(TransferSearchBloc bloc) {
      final selection = bloc.state.selection;
      expect(selection.direction, TransferDirection.hsrToTra);
      expect(selection.departure, _remembered.departure);
      expect(selection.transferStation, _liujia);
      expect(selection.arrival, _remembered.arrival);
    }

    blocTest<TransferSearchBloc, TransferSearchState>(
      '有記憶時帶回方向與三個車站，不會因此再存一次',
      setUp: () => when(mockMemoryRepo.getLastSelection())
          .thenAnswer((_) async => _remembered),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) => bloc.add(const TransferSearchEvent.stationsLoaded(
        traStations: _traStations,
        hsrStations: _hsrStations,
      )),
      verify: (bloc) {
        expectRemembered(bloc);
        verifyNever(mockMemoryRepo.saveLastSelection(any));
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '記憶比轉乘站清單與車站清單都晚到，仍然帶回',
      setUp: () => when(mockMemoryRepo.getLastSelection()).thenAnswer(
          (_) => Future.delayed(
              const Duration(milliseconds: 20), () => _remembered)),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) => bloc.add(const TransferSearchEvent.stationsLoaded(
        traStations: _traStations,
        hsrStations: _hsrStations,
      )),
      wait: const Duration(milliseconds: 50),
      verify: expectRemembered,
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '轉乘站清單載入失敗後重試，仍選記住的那一對',
      setUp: () {
        when(mockMemoryRepo.getLastSelection())
            .thenAnswer((_) async => _remembered);
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => throw Exception('Network error'));
      },
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await bloc.stream.firstWhere(
            (s) => s.transferStationsStatus == TransferStationsStatus.failed);
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => [_taipei, _liujia]);
        bloc.add(const TransferSearchEvent.loadTransferStations());
      },
      verify: expectRemembered,
    );

    // 六家在台鐵那一側是 1194，高鐵那一側換成別站就不是同一對
    blocTest<TransferSearchBloc, TransferSearchState>(
      '記住的那一對不在清單裡時換成台北 : 台北，其他照記憶',
      setUp: () => when(mockMemoryRepo.getLastSelection()).thenAnswer(
          (_) async => _remembered.copyWith(transferHsrStationId: '1010')),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      verify: (bloc) {
        expect(bloc.state.selection.transferStation, _taipei);
        expect(bloc.state.selection.departure, _remembered.departure);
        expect(bloc.state.selection.arrival, _remembered.arrival);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '記住的車站沒有代碼、車站清單又比記憶早到時，代碼仍對得出來',
      setUp: () => when(mockMemoryRepo.getLastSelection()).thenAnswer(
          (_) => Future.delayed(
              const Duration(milliseconds: 20),
              () => _remembered.copyWith(
                    departure:
                        const Station(stationId: '', stationName: '左營'),
                    arrival: const Station(stationId: '', stationName: '松山'),
                  ))),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) => bloc.add(const TransferSearchEvent.stationsLoaded(
        traStations: _traStations,
        hsrStations: _hsrStations,
      )),
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        expect(bloc.state.selection.departure.stationId, '1070');
        expect(bloc.state.selection.arrival.stationId, '0990');
        expect(bloc.state.selection.canSearch, isTrue);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '讀記憶失敗時用預設',
      setUp: () => when(mockMemoryRepo.getLastSelection())
          .thenAnswer((_) async => throw Exception('db error')),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: _ready,
      verify: (bloc) {
        expect(bloc.state.selection.departure.stationName, '松山');
        expect(bloc.state.selection.transferStation, _taipei);
        expect(bloc.state.selection.arrival.stationName, '左營');
      },
    );
  });

  group('存下記憶', () {
    Future<void> loaded(TransferSearchBloc bloc) => bloc.stream.firstWhere(
        (s) => s.transferStationsStatus == TransferStationsStatus.loaded);

    TransferMemory lastSaved() =>
        verify(mockMemoryRepo.saveLastSelection(captureAny)).captured.last
            as TransferMemory;

    const base = TransferMemory(
      direction: TransferDirection.traToHsr,
      departure: Station(stationId: '0990', stationName: '松山', city: '臺北市'),
      transferTraStationId: '1000',
      transferHsrStationId: '1000',
      arrival: Station(stationId: '1070', stationName: '左營'),
    );

    final changes = <String, (TransferSearchEvent, TransferMemory)>{
      '選出發站': (
        TransferSearchEvent.selectDepartureStation(_traStations[2]),
        base.copyWith(departure: _traStations[2]),
      ),
      '選到達站': (
        const TransferSearchEvent.selectArrivalStation(
            Station(stationId: '1020', stationName: '桃園')),
        base.copyWith(
            arrival: const Station(stationId: '1020', stationName: '桃園')),
      ),
      '選轉乘站': (
        const TransferSearchEvent.selectTransferStation(_liujia),
        base.copyWith(
            transferTraStationId: '1194', transferHsrStationId: '1030'),
      ),
      '切換方向': (
        const TransferSearchEvent.changeDirection(TransferDirection.hsrToTra),
        base.copyWith(
          direction: TransferDirection.hsrToTra,
          departure: base.arrival,
          arrival: base.departure,
        ),
      ),
    };
    for (final MapEntry(key: name, value: (event, saved)) in changes.entries) {
      blocTest<TransferSearchBloc, TransferSearchState>(
        '$name後立刻存下整組選擇',
        build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
        act: (bloc) async {
          await _ready(bloc);
          bloc.add(event);
        },
        verify: (_) => expect(lastSaved(), saved),
      );
    }

    blocTest<TransferSearchBloc, TransferSearchState>(
      '清單載入與對出預設代碼不存',
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: _ready,
      verify: (_) => verifyNever(mockMemoryRepo.saveLastSelection(any)),
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '轉乘站清單取不到時改選，原本記住的轉乘站還在；重試後仍選那一對',
      setUp: () {
        when(mockMemoryRepo.getLastSelection())
            .thenAnswer((_) async => _remembered);
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => throw Exception('Network error'));
      },
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await bloc.stream.firstWhere(
            (s) => s.transferStationsStatus == TransferStationsStatus.failed);
        bloc.add(const TransferSearchEvent.changeDirection(
            TransferDirection.traToHsr));
        when(mockRepo.getTransferStations())
            .thenAnswer((_) async => [_taipei, _liujia]);
        bloc.add(const TransferSearchEvent.loadTransferStations());
        await loaded(bloc);
      },
      verify: (bloc) {
        final saved = lastSaved();
        expect(saved.direction, TransferDirection.traToHsr);
        expect(saved.departure, _remembered.arrival);
        expect(saved.transferTraStationId, '1194');
        expect(saved.transferHsrStationId, '1030');
        expect(bloc.state.selection.direction, TransferDirection.traToHsr);
        expect(bloc.state.selection.transferStation, _liujia);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '記憶還沒讀完就改選：不被晚到的記憶蓋掉，記住的轉乘站也不會弄丟',
      setUp: () => when(mockMemoryRepo.getLastSelection()).thenAnswer(
          (_) => Future.delayed(
              const Duration(milliseconds: 20), () => _remembered)),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) =>
          bloc.add(TransferSearchEvent.selectDepartureStation(_traStations[2])),
      wait: const Duration(milliseconds: 50),
      verify: (bloc) {
        final selection = bloc.state.selection;
        expect(selection.direction, TransferDirection.traToHsr);
        expect(selection.departure, _traStations[2]);
        expect(selection.arrival.stationName, '左營');
        expect(selection.transferStation, _liujia);

        final saved = lastSaved();
        expect(saved.departure, _traStations[2]);
        expect(saved.transferTraStationId, '1194');
        expect(saved.transferHsrStationId, '1030');
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '存檔失敗不影響這次的選擇',
      setUp: () => when(mockMemoryRepo.saveLastSelection(any))
          .thenAnswer((_) async => throw Exception('db error')),
      build: () => TransferSearchBloc(mockRepo, mockMemoryRepo),
      act: (bloc) async {
        await loaded(bloc);
        bloc.add(const TransferSearchEvent.selectTransferStation(_liujia));
      },
      verify: (bloc) => expect(bloc.state.selection.transferStation, _liujia),
    );
  });
}
