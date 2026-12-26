import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/core/cubit/last_search_cubit.dart';

void main() {
  const tTraSearch = {'origin': '1000', 'railwayType': 'tra'};
  const tHsrSearch = {'origin': '0990', 'railwayType': 'hsr'};

  group('LastSearchCubit', () {
    test('這次開 App 還沒查過時是 null', () async {
      final cubit = LastSearchCubit();

      expect(cubit.state, isNull);
      await cubit.close();
    });

    blocTest<LastSearchCubit, Map<String, dynamic>?>(
      '只留最後一次的查詢',
      build: LastSearchCubit.new,
      act: (cubit) => cubit
        ..remember(tTraSearch)
        ..remember(tHsrSearch),
      expect: () => [tTraSearch, tHsrSearch],
    );
  });
}
