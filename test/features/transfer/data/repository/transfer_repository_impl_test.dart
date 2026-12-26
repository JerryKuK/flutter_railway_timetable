import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/transfer/data/datasource/transfer_api_service.dart';
import 'package:flutter_railway_timetable/features/transfer/data/dto/transfer_stations_response_dto.dart';
import 'package:flutter_railway_timetable/features/transfer/data/repository/transfer_repository_impl.dart';

@GenerateMocks([TransferApiService])
import 'transfer_repository_impl_test.mocks.dart';

TransferStationDto _pair(
        String traId, String traName, String thsrId, String thsrName) =>
    TransferStationDto(
      tra: TransferStationSideDto(stationId: traId, nameZh: traName),
      thsr: TransferStationSideDto(stationId: thsrId, nameZh: thsrName),
    );

void main() {
  late MockTransferApiService mockApiService;
  late TransferRepositoryImpl repository;

  setUp(() {
    mockApiService = MockTransferApiService();
    repository = TransferRepositoryImpl(mockApiService);
  });

  group('TransferRepositoryImpl.getTransferStations', () {
    final response = TransferStationsResponseDto(transferStations: [
      _pair('0980', '南港', '0990', '南港'),
      _pair('1000', '臺北', '1000', '台北'),
      _pair('1020', '板橋', '1010', '板橋'),
      _pair('1194', '六家', '1030', '新竹'),
      _pair('3150', '豐富', '1035', '苗栗'),
      _pair('3340', '新烏日', '1040', '臺中'),
      _pair('4272', '沙崙', '1060', '台南'),
      _pair('4340', '新左營', '1070', '左營'),
    ]);

    test('轉成 8 對，順序與後端相同，兩側站名的「臺」都顯示成「台」', () async {
      when(mockApiService.getTransferStations())
          .thenAnswer((_) async => response);

      final result = await repository.getTransferStations();

      expect(
        result.map((s) =>
            '${s.tra.stationId} ${s.tra.stationName} : '
            '${s.hsr.stationId} ${s.hsr.stationName}'),
        [
          '0980 南港 : 0990 南港',
          '1000 台北 : 1000 台北',
          '1020 板橋 : 1010 板橋',
          '1194 六家 : 1030 新竹',
          '3150 豐富 : 1035 苗栗',
          '3340 新烏日 : 1040 台中',
          '4272 沙崙 : 1060 台南',
          '4340 新左營 : 1070 左營',
        ],
      );
    });

    test('第二次呼叫用記憶體快取，不再打後端', () async {
      when(mockApiService.getTransferStations())
          .thenAnswer((_) async => response);

      await repository.getTransferStations();
      await repository.getTransferStations();

      verify(mockApiService.getTransferStations()).called(1);
    });

    test('失敗時拋出錯誤且不快取，再呼叫一次會重新打後端', () async {
      when(mockApiService.getTransferStations())
          .thenAnswer((_) async => throw Exception('Network error'));
      await expectLater(repository.getTransferStations(), throwsException);

      when(mockApiService.getTransferStations())
          .thenAnswer((_) async => response);

      expect((await repository.getTransferStations()).length, 8);
    });
  });
}
