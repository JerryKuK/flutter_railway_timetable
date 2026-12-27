import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../features/home/domain/entity/timetable_search.dart';
import '../../features/home/presentation/page/home_page.dart';
import '../../features/timetable/presentation/page/timetable_no_search_page.dart';
import '../../features/timetable/presentation/page/timetable_page.dart';
import '../../features/my_tickets/presentation/page/my_tickets_page.dart';
import '../../features/transfer/presentation/page/transfer_result_page.dart';
import '../../features/profile/presentation/page/profile_page.dart';
import '../widgets/app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomePage()),
        ),
        GoRoute(
          path: '/timetable',
          pageBuilder: (context, state) => NoTransitionPage(
            child: timetableTabPage(state.extra as TimetableSearch?),
          ),
        ),
        GoRoute(
          path: '/my-tickets',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: MyTicketsPage()),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProfilePage()),
        ),
      ],
    ),
  ],
);

/// 時刻表分頁要顯示的頁面；[search] 是 null 表示這次開 App 還沒查過。
Widget timetableTabPage(TimetableSearch? search) => switch (search) {
      TransferSearch(:final query) => TransferResultPage(query: query),
      SingleRailwaySearch() => TimetablePage(
          origin: search.origin,
          destination: search.destination,
          date: search.date,
          time: search.time,
          originName: search.originName,
          destinationName: search.destinationName,
          railwayType: search.type,
        ),
      null => const TimetableNoSearchPage(),
    };
