import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/home/presentation/widget/station_picker_modal.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';

List<Station> _in(String city, List<String> names) => [
      for (final name in names)
        Station(stationId: '$city-$name', stationName: name, city: city),
    ];

// 刻意不照地理順序給，縣市的順序要由選站視窗決定。
final _stations = [
  ..._in('花蓮縣', ['新城', '花蓮', '吉安', '玉里']),
  ..._in('臺北市', ['南港', '松山', '臺北', '萬華']),
  ..._in('基隆市', ['基隆', '三坑', '八堵', '七堵', '百福']),
  ..._in('新北市', ['板橋', '浮洲', '樹林', '山佳', '鶯歌']),
  ..._in('桃園市', ['桃園', '內壢', '中壢', '埔心', '楊梅']),
  ..._in('臺中市', ['豐原', '潭子', '臺中', '烏日', '新烏日']),
  ..._in('高雄市', ['岡山', '楠梓', '左營', '高雄', '路竹']),
];

/// 在手機大小的畫面開啟選站視窗；回傳的函式取得旅客選到的車站。
Future<Station? Function()> _openPicker(
  WidgetTester tester, {
  List<Station>? stations,
  String? selectedStationId,
  RailwayType railwayType = RailwayType.tra,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  Station? picked;
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            picked = await showStationPickerModal(
              context,
              title: '選擇出發站',
              stations: stations ?? _stations,
              selectedStationId: selectedStationId,
              railwayType: railwayType,
            );
          },
          child: const Text('開啟'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('開啟'));
  await tester.pumpAndSettle();
  return () => picked;
}

Finder _inRail(String text) => find.descendant(
      of: find.byKey(StationPickerModal.cityRailKey),
      matching: find.text(text),
    );

Finder _inList(String text) => find.descendant(
      of: find.byKey(StationPickerModal.stationListKey),
      matching: find.text(text),
    );

void main() {
  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  double listTop(WidgetTester tester) =>
      top(tester, find.byKey(StationPickerModal.stationListKey));

  /// 縣市標題貼在清單最上面（標題列高 28）。
  Matcher atListTop(WidgetTester tester) =>
      inInclusiveRange(listTop(tester), listTop(tester) + 28);

  /// 左側目前標示的縣市。
  Matcher marked(bool value) => isSemantics(isSelected: value);

  group('左側的縣市索引', () {
    testWidgets('開啟時清單停在已選車站的縣市，左側標示該縣市', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openPicker(tester, selectedStationId: '臺中市-臺中');

      expect(top(tester, _inList('臺中市')), atListTop(tester));
      expect(_inList('臺中'), findsOneWidget);
      expect(tester.getSemantics(_inRail('臺中市')), marked(true));
      expect(tester.getSemantics(_inRail('基隆市')), marked(false));
      semantics.dispose();
    });

    testWidgets('已選車站在縣市的後段時，開啟就看得到它與前一站', (tester) async {
      final semantics = tester.ensureSemantics();
      final names = [for (var i = 10; i < 40; i++) '新北$i站'];
      await _openPicker(
        tester,
        stations: [
          ..._in('基隆市', ['基隆']),
          ..._in('新北市', names),
          ..._in('桃園市', ['桃園']),
        ],
        selectedStationId: '新北市-${names[20]}',
      );

      expect(_inList(names[20]).hitTestable(), findsOneWidget);
      expect(_inList(names[19]).hitTestable(), findsOneWidget);
      expect(top(tester, _inList('新北市')), atListTop(tester));
      expect(tester.getSemantics(_inRail('新北市')), marked(true));
      semantics.dispose();
    });

    testWidgets('點左側的縣市，清單跳到該縣市的車站', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openPicker(tester);
      expect(_inList('岡山'), findsNothing);

      await tester.tap(_inRail('高雄市'));
      await tester.pumpAndSettle();

      expect(top(tester, _inList('高雄市')), atListTop(tester));
      expect(_inList('岡山'), findsOneWidget);
      expect(tester.getSemantics(_inRail('高雄市')), marked(true));
      expect(tester.getSemantics(_inRail('基隆市')), marked(false));
      semantics.dispose();
    });

    testWidgets('滑動清單，左側跟著標示滑到的縣市', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openPicker(tester);
      expect(tester.getSemantics(_inRail('基隆市')), marked(true));

      // 基隆市這一段有 5 站，滑過它就進到臺北市。
      await tester.drag(_inList('八堵'), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(tester.getSemantics(_inRail('臺北市')), marked(true));
      expect(tester.getSemantics(_inRail('基隆市')), marked(false));
      semantics.dispose();
    });

    testWidgets('滑到的縣市在左側畫面外時，左側自動捲到看得見', (tester) async {
      // 20 個縣市，左側一頁放不下。
      final cities = [for (var i = 10; i < 30; i++) '第$i縣'];
      await _openPicker(tester, stations: [
        for (final city in cities) ..._in(city, ['$city甲站', '$city乙站']),
      ]);
      expect(_inRail(cities.last).hitTestable(), findsNothing);

      await tester.tap(_inRail(cities[10]));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        _inList('${cities.last}甲站'),
        find.byKey(StationPickerModal.stationListKey),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(_inRail(cities.last).hitTestable(), findsOneWidget);
    });
  });

  group('視窗高度', () {
    double sheetHeight(WidgetTester tester) =>
        tester.getSize(find.byType(StationPickerModal)).height;

    testWidgets('開啟時是畫面的 75%，往上拖標題列最高到 95%', (tester) async {
      await _openPicker(tester);
      expect(sheetHeight(tester), closeTo(844 * 0.75, 1));

      await tester.drag(find.text('選擇出發站'), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(sheetHeight(tester), closeTo(844 * 0.95, 1));
      expect(_inList('基隆'), findsOneWidget);
    });
  });

  group('顏色', () {
    Color checkColor(WidgetTester tester) =>
        tester.widget<Icon>(find.byIcon(Icons.check)).color!;

    testWidgets('台鐵的已選車站用藍色標記', (tester) async {
      await _openPicker(tester, selectedStationId: '基隆市-八堵');

      expect(checkColor(tester), const Color(0xFF2E72B8));
    });

    testWidgets('高鐵的已選車站用橘色標記', (tester) async {
      await _openPicker(
        tester,
        selectedStationId: '基隆市-八堵',
        railwayType: RailwayType.hsr,
      );

      expect(checkColor(tester), const Color(0xFFC86820));
    });
  });

  group('搜尋', () {
    testWidgets('輸入關鍵字：左側消失，由北到南列出站名含關鍵字的車站與所在縣市', (tester) async {
      await _openPicker(tester);

      await tester.enterText(find.byType(TextField), '山');
      await tester.pumpAndSettle();

      expect(find.byKey(StationPickerModal.cityRailKey), findsNothing);
      final tops = [
        top(tester, find.text('松山')),
        top(tester, find.text('臺北市')),
        top(tester, find.text('山佳')),
        top(tester, find.text('新北市')),
        top(tester, find.text('岡山')),
        top(tester, find.text('高雄市')),
      ];
      expect(tops, [...tops]..sort());
      expect(tops.toSet().length, 6);
      expect(find.text('基隆'), findsNothing);
    });

    testWidgets('輸入「台」找得到站名寫成「臺」的車站', (tester) async {
      await _openPicker(tester);

      await tester.enterText(find.byType(TextField), '台');
      await tester.pumpAndSettle();

      expect(find.text('臺北'), findsOneWidget);
      expect(find.text('臺中'), findsOneWidget);
    });

    testWidgets('沒有站名含關鍵字時說明找不到', (tester) async {
      await _openPicker(tester);

      await tester.enterText(find.byType(TextField), '火星');
      await tester.pumpAndSettle();

      expect(find.text('找不到「火星」的車站'), findsOneWidget);
    });

    testWidgets('清空關鍵字後回到原本捲到的縣市', (tester) async {
      await _openPicker(tester);
      await tester.tap(_inRail('高雄市'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '山');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();

      expect(top(tester, _inList('高雄市')), atListTop(tester));
    });
  });

  group('車站清單', () {
    testWidgets('點車站後視窗關閉並回傳該站', (tester) async {
      final picked = await _openPicker(tester);

      await tester.tap(_inList('八堵'));
      await tester.pumpAndSettle();

      expect(
        picked(),
        const Station(stationId: '基隆市-八堵', stationName: '八堵', city: '基隆市'),
      );
      expect(find.text('選擇出發站'), findsNothing);
    });

    testWidgets('車站依縣市分段，縣市由北到南排', (tester) async {
      await _openPicker(tester);

      final tops = [
        top(tester, _inList('基隆市')),
        top(tester, _inList('基隆')),
        top(tester, _inList('臺北市')),
        top(tester, _inList('南港')),
      ];
      expect(tops, [...tops]..sort());
      expect(tops.toSet().length, 4);
    });

    testWidgets('沒有任何車站時說明沒有車站資料', (tester) async {
      await _openPicker(tester, stations: const []);

      expect(find.text('沒有車站資料'), findsOneWidget);
    });

    testWidgets('沒有縣市的車站歸在最後的「其他」', (tester) async {
      await _openPicker(tester, stations: [
        const Station(stationId: 'x', stationName: '某站'),
        ..._in('基隆市', ['基隆']),
      ]);

      final tops = [
        top(tester, _inList('基隆市')),
        top(tester, _inList('其他')),
        top(tester, _inList('某站')),
      ];
      expect(tops, [...tops]..sort());
      expect(tops.toSet().length, 3);
    });
  });
}
