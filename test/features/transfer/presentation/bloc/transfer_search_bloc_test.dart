import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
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
const _liujia = TransferStation(
  tra: Station(stationId: '1194', stationName: '六家'),
  hsr: Station(stationId: '1030', stationName: '新竹'),
);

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

      expect(bloc.state.direction, TransferDirection.traToHsr);
      expect(bloc.state.departureStation, '松山');
      expect(bloc.state.arrivalStation, '左營');
      expect(bloc.state.transferStation, isNull);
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
        expect(bloc.state.transferStation, _taipei);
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
            .having((s) => s.transferStation, 'transferStation', isNull),
        isA<TransferSearchState>().having((s) => s.transferStationsStatus,
            'status', TransferStationsStatus.loading),
        isA<TransferSearchState>()
            .having((s) => s.transferStationsStatus, 'status',
                TransferStationsStatus.loaded)
            .having((s) => s.transferStation, 'transferStation', _taipei),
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
      verify: (bloc) => expect(bloc.state.transferStation, _liujia),
    );
  });
}
