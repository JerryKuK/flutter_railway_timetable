import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:flutter_railway_timetable/core/cubit/railway_type_cubit.dart';
import 'package:flutter_railway_timetable/core/di/injection.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/core/router/app_router.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/repository/timetable_repository.dart';

@GenerateMocks([TimetableRepository])
import 'app_router_test.mocks.dart';

void main() {
  late MockTimetableRepository mockRepository;

  setUp(() {
    mockRepository = MockTimetableRepository();
    getIt.registerSingleton<TimetableRepository>(mockRepository);
  });

  tearDown(getIt.reset);

  /// 在手機大小的畫面顯示還沒查過時的時刻表分頁。
  Future<void> pumpTabWithoutSearch(
      WidgetTester tester, RailwayType selected) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: BlocProvider(
        create: (_) => RailwayTypeCubit()..switchTo(selected),
        child: timetableTabPage(null),
      ),
    ));
    await tester.pump();
  }

  testWidgets('還沒查過就進時刻表分頁：顯示提示，不向後端查詢', (tester) async {
    await pumpTabWithoutSearch(tester, RailwayType.tra);

    expect(find.text('還沒有查詢，請先到首頁選擇車站'), findsOneWidget);
    expect(find.text('台鐵時刻表'), findsOneWidget);
    verifyZeroInteractions(mockRepository);
  });

  testWidgets('還沒查過就進時刻表分頁：標題跟著目前選的鐵路系統', (tester) async {
    await pumpTabWithoutSearch(tester, RailwayType.hsr);

    expect(find.text('高鐵時刻表'), findsOneWidget);
  });
}
