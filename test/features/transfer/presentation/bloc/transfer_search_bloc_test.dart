import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_selection.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/repository/transfer_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_search_bloc.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_search_event.dart';
import 'package:flutter_railway_timetable/features/transfer/presentation/bloc/transfer_search_state.dart';

@GenerateMocks([TransferRepository])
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

  setUp(() {
    mockRepo = MockTransferRepository();
    when(mockRepo.getTransferStations())
        .thenAnswer((_) async => [_nangang, _taipei, _liujia]);
  });

  group('TransferSearchBloc', () {
    test('一開始是台鐵轉乘高鐵、松山到左營，轉乘站清單載入中', () async {
      final bloc = TransferSearchBloc(mockRepo);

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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
      act: (bloc) async {
        await bloc.stream.firstWhere(
            (s) => s.transferStationsStatus == TransferStationsStatus.loaded);
        bloc.add(const TransferSearchEvent.selectTransferStation(_liujia));
      },
      verify: (bloc) => expect(bloc.state.selection.transferStation, _liujia),
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '車站清單載入後，預設車站的代碼用站名從第一段與第二段的清單對出來',
      build: () => TransferSearchBloc(mockRepo),
      act: _ready,
      verify: (bloc) {
        expect(bloc.state.selection.departure.stationId, '0990');
        expect(bloc.state.selection.arrival.stationId, '1070');
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '選出發站與到達站後更新，站名的「臺」顯示成「台」，再次收到車站清單不會蓋掉',
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
      act: _ready,
      verify: (bloc) {
        expect(bloc.state.selection.canSearch, isTrue);
        expect(bloc.state.selection.searchBlock, isNull);
      },
    );

    blocTest<TransferSearchBloc, TransferSearchState>(
      '出發站是轉乘站第一段那一側的車站時不能查，帶著原因',
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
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
      build: () => TransferSearchBloc(mockRepo),
      verify: (bloc) {
        expect(
            bloc.state.transferStationsStatus, TransferStationsStatus.loaded);
        expect(bloc.state.selection.canSearch, isFalse);
      },
    );
  });
}
