import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/core/cubit/last_search_cubit.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/core/router/timetable_search.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_query.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_station.dart';

void main() {
  const tTraSearch = TimetableSearch.singleRailway(
    type: RailwayType.tra,
    origin: '1000',
    destination: '4400',
    originName: '台北',
    destinationName: '高雄',
    date: '2026-07-01',
    time: '09:00',
  );
  const tTransferSearch = TimetableSearch.transfer(TransferQuery(
    direction: TransferDirection.hsrToTra,
    departure: Station(stationId: '1070', stationName: '左營'),
    transferStation: TransferStation(
      tra: Station(stationId: '1000', stationName: '台北'),
      hsr: Station(stationId: '1000', stationName: '台北'),
    ),
    arrival: Station(stationId: '0990', stationName: '松山'),
    date: '2026-07-01',
    time: '09:00',
  ));

  group('LastSearchCubit', () {
    test('這次開 App 還沒查過時是 null', () async {
      final cubit = LastSearchCubit();

      expect(cubit.state, isNull);
      await cubit.close();
    });

    blocTest<LastSearchCubit, TimetableSearch?>(
      '只留最後一次的查詢',
      build: LastSearchCubit.new,
      act: (cubit) => cubit
        ..remember(tTraSearch)
        ..remember(tTransferSearch),
      expect: () => [tTraSearch, tTransferSearch],
    );

    test('查詢的鐵路系統：台鐵、高鐵是查的那一個，轉乘是第一段的', () {
      expect(tTraSearch.railwayType, RailwayType.tra);
      expect(tTransferSearch.railwayType, RailwayType.hsr);
    });
  });
}
