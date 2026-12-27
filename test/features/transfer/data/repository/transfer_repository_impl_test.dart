import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/timetable_response_dto.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/train.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_date_unavailable_exception.dart';
import 'package:flutter_railway_timetable/features/transfer/data/datasource/transfer_api_service.dart';
import 'package:flutter_railway_timetable/features/transfer/data/dto/transfer_stations_response_dto.dart';
import 'package:flutter_railway_timetable/features/transfer/data/dto/transfer_timetable_response_dto.dart';
import 'package:flutter_railway_timetable/features/transfer/data/repository/transfer_repository_impl.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/exception/timetable_query_exception.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_first_leg.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_page.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_query.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_station.dart';

@GenerateMocks([TransferApiService])
import 'transfer_repository_impl_test.mocks.dart';

TransferStationDto _pair(
        String traId, String traName, String thsrId, String thsrName) =>
    TransferStationDto(
      tra: TransferStationSideDto(stationId: traId, nameZh: traName),
      thsr: TransferStationSideDto(stationId: thsrId, nameZh: thsrName),
    );

// 六家與新竹兩側的代碼不同，看得出 via 送的是哪一側
const _liujia = TransferStation(
  tra: Station(stationId: '1194', stationName: '六家'),
  hsr: Station(stationId: '1030', stationName: '新竹'),
);

const _traToHsr = TransferQuery(
  direction: TransferDirection.traToHsr,
  departure: Station(stationId: '1210', stationName: '新竹'),
  transferStation: _liujia,
  arrival: Station(stationId: '1070', stationName: '左營'),
  date: '2026-12-09',
  time: '08:00',
);

const _hsrToTra = TransferQuery(
  direction: TransferDirection.hsrToTra,
  departure: Station(stationId: '1070', stationName: '左營'),
  transferStation: _liujia,
  arrival: Station(stationId: '1210', stationName: '新竹'),
  date: '2026-12-09',
  time: '08:00',
);

DioException _httpError(int statusCode) => DioException(
      requestOptions: RequestOptions(path: '/api/v1/transfers'),
      response: Response(
        requestOptions: RequestOptions(path: '/api/v1/transfers'),
        statusCode: statusCode,
      ),
      type: DioExceptionType.badResponse,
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

    test('轉成 8 對，順序與後端相同，兩側站名的「台」都換成「臺」', () async {
      when(mockApiService.getTransferStations())
          .thenAnswer((_) async => response);

      final result = await repository.getTransferStations();

      expect(
        result.map((s) =>
            '${s.tra.stationId} ${s.tra.stationName} : '
            '${s.hsr.stationId} ${s.hsr.stationName}'),
        [
          '0980 南港 : 0990 南港',
          '1000 臺北 : 1000 臺北',
          '1020 板橋 : 1010 板橋',
          '1194 六家 : 1030 新竹',
          '3150 豐富 : 1035 苗栗',
          '3340 新烏日 : 1040 臺中',
          '4272 沙崙 : 1060 臺南',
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

  group('TransferRepositoryImpl.getTransferTimetable 台鐵轉乘高鐵', () {
    void stub(List<TraFirstLegDto> trains, {int total = 23}) {
      when(mockApiService.getTraToThsrTimetable(any, any, any, any, any, any))
          .thenAnswer((_) async =>
              TraToThsrTimetableResponseDto(total: total, trains: trains));
    }

    TraFirstLegDto firstLeg({
      TraFaresDto? fares = const TraFaresDto(adult: 16),
      List<ThsrSecondLegDto> secondLegs = const [],
    }) =>
        TraFirstLegDto(
          trainNo: '1804',
          trainTypeNameZh: '區間',
          departureTime: DateTime.parse('2026-12-09T08:05:00+08:00'),
          arrivalTime: DateTime.parse('2026-12-09T08:25:00+08:00'),
          fares: fares,
          secondLegs: secondLegs,
        );

    ThsrSecondLegDto secondLeg({ThsrFaresDto? fares}) => ThsrSecondLegDto(
          trainNo: '0803',
          departureTime: DateTime.parse('2026-12-09T08:37:00+08:00'),
          arrivalTime: DateTime.parse('2026-12-09T10:00:00+08:00'),
          fares: fares,
          // 刻意跟時間相減（12 分）不同，看得出用的是後端回的值
          transferMinutes: 13,
        );

    test('第一段是台鐵（成人價），第二段是高鐵（自由座），轉乘分鐘數用後端回的值', () async {
      stub([
        firstLeg(secondLegs: [
          secondLeg(fares: const ThsrFaresDto(unreserved: 1160)),
        ]),
      ]);

      final page =
          await repository.getTransferTimetable(_traToHsr, page: 1);

      expect(
        page,
        const TransferPage(total: 23, firstLegs: [
          TransferFirstLeg(
            train: Train(
              trainNo: '1804',
              trainTypeName: '區間',
              departureTime: '08:05',
              arrivalTime: '08:25',
              travelTime: '20 分',
              fare: 16,
            ),
            secondLegs: [
              TransferSecondLeg(
                train: Train(
                  trainNo: '0803',
                  trainTypeName: '高鐵',
                  departureTime: '08:37',
                  arrivalTime: '10:00',
                  travelTime: '1 時 23 分',
                  fare: 1160,
                ),
                transferMinutes: 13,
              ),
            ],
          ),
        ]),
      );
    });

    test('兩段的 fares 是 null 時都沒有票價', () async {
      stub([
        firstLeg(fares: null, secondLegs: [secondLeg()]),
      ]);

      final leg = (await repository.getTransferTimetable(_traToHsr, page: 1))
          .firstLegs
          .single;

      expect(leg.train.fare, isNull);
      expect(leg.secondLegs.single.train.fare, isNull);
    });

    test('second_legs 是空陣列時交出沒有第二段的第一段', () async {
      stub([firstLeg()]);

      final leg = (await repository.getTransferTimetable(_traToHsr, page: 1))
          .firstLegs
          .single;

      expect(leg.train.trainNo, '1804');
      expect(leg.secondLegs, isEmpty);
    });

    test('via 送轉乘站在台鐵那一側的代碼，並帶日期、出發時間與頁碼', () async {
      stub([]);

      await repository.getTransferTimetable(_traToHsr, page: 2);

      verify(mockApiService.getTraToThsrTimetable(
              '1210', '1194', '1070', '2026-12-09', '08:00', 2))
          .called(1);
    });

    test('404 變成「這天尚未提供」的領域例外', () async {
      when(mockApiService.getTraToThsrTimetable(any, any, any, any, any, any))
          .thenThrow(_httpError(404));

      expect(() => repository.getTransferTimetable(_traToHsr, page: 1),
          throwsA(isA<TimetableDateUnavailableException>()));
    });

    test('429 換成原因是頻率超限的查詢失敗', () async {
      when(mockApiService.getTraToThsrTimetable(any, any, any, any, any, any))
          .thenThrow(_httpError(429));

      expect(
        () => repository.getTransferTimetable(_traToHsr, page: 1),
        throwsA(isA<TimetableQueryException>().having(
            (e) => e.reason, 'reason', TimetableQueryFailure.rateLimited)),
      );
    });

    test('逾時換成原因是逾時的查詢失敗', () async {
      when(mockApiService.getTraToThsrTimetable(any, any, any, any, any, any))
          .thenThrow(DioException(
        requestOptions: RequestOptions(path: '/api/v1/transfers'),
        type: DioExceptionType.receiveTimeout,
      ));

      expect(
        () => repository.getTransferTimetable(_traToHsr, page: 1),
        throwsA(isA<TimetableQueryException>()
            .having((e) => e.reason, 'reason', TimetableQueryFailure.timeout)),
      );
    });

    test('其他錯誤換成原因是其他的查詢失敗', () async {
      when(mockApiService.getTraToThsrTimetable(any, any, any, any, any, any))
          .thenThrow(_httpError(500));

      expect(
        () => repository.getTransferTimetable(_traToHsr, page: 1),
        throwsA(isA<TimetableQueryException>()
            .having((e) => e.reason, 'reason', TimetableQueryFailure.other)),
      );
    });
  });

  group('TransferRepositoryImpl.getTransferTimetable 高鐵轉乘台鐵', () {
    void stub(List<ThsrFirstLegDto> trains) {
      when(mockApiService.getThsrToTraTimetable(any, any, any, any, any, any))
          .thenAnswer((_) async =>
              ThsrToTraTimetableResponseDto(total: 5, trains: trains));
    }

    test('第一段是高鐵（自由座），第二段是台鐵（成人價）', () async {
      stub([
        ThsrFirstLegDto(
          trainNo: '0108',
          departureTime: DateTime.parse('2026-12-09T08:10:00+08:00'),
          arrivalTime: DateTime.parse('2026-12-09T09:40:00+08:00'),
          fares: const ThsrFaresDto(unreserved: 1160),
          secondLegs: [
            TraSecondLegDto(
              trainNo: '1807',
              trainTypeNameZh: '區間',
              departureTime: DateTime.parse('2026-12-09T09:55:00+08:00'),
              arrivalTime: DateTime.parse('2026-12-09T10:15:00+08:00'),
              fares: const TraFaresDto(adult: 16),
              transferMinutes: 15,
            ),
          ],
        ),
      ]);

      final page =
          await repository.getTransferTimetable(_hsrToTra, page: 1);

      expect(
        page,
        const TransferPage(total: 5, firstLegs: [
          TransferFirstLeg(
            train: Train(
              trainNo: '0108',
              trainTypeName: '高鐵',
              departureTime: '08:10',
              arrivalTime: '09:40',
              travelTime: '1 時 30 分',
              fare: 1160,
            ),
            secondLegs: [
              TransferSecondLeg(
                train: Train(
                  trainNo: '1807',
                  trainTypeName: '區間',
                  departureTime: '09:55',
                  arrivalTime: '10:15',
                  travelTime: '20 分',
                  fare: 16,
                ),
                transferMinutes: 15,
              ),
            ],
          ),
        ]),
      );
    });

    test('via 送轉乘站在高鐵那一側的代碼', () async {
      stub([]);

      await repository.getTransferTimetable(_hsrToTra, page: 1);

      verify(mockApiService.getThsrToTraTimetable(
              '1070', '1030', '1210', '2026-12-09', '08:00', 1))
          .called(1);
    });

    test('404 變成「這天尚未提供」的領域例外', () async {
      when(mockApiService.getThsrToTraTimetable(any, any, any, any, any, any))
          .thenThrow(_httpError(404));

      expect(() => repository.getTransferTimetable(_hsrToTra, page: 1),
          throwsA(isA<TimetableDateUnavailableException>()));
    });
  });
}
