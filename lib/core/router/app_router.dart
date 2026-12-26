import 'package:go_router/go_router.dart';
import '../../features/home/presentation/page/home_page.dart';
import '../../features/timetable/presentation/page/timetable_page.dart';
import '../../features/my_tickets/presentation/page/my_tickets_page.dart';
import '../../features/transfer/presentation/page/transfer_result_page.dart';
import '../../features/profile/presentation/page/profile_page.dart';
import '../widgets/app_shell.dart';
import 'timetable_search.dart';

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
          pageBuilder: (context, state) {
            final search = state.extra as TimetableSearch?;
            return NoTransitionPage(
              child: switch (search) {
                TransferSearch(:final query) =>
                  TransferResultPage(query: query),
                SingleRailwaySearch() => TimetablePage(
                    origin: search.origin,
                    destination: search.destination,
                    date: search.date,
                    time: search.time,
                    originName: search.originName,
                    destinationName: search.destinationName,
                    railwayType: search.type,
                  ),
                // 還沒查過就點「時刻表」
                null => const TimetablePage(
                    origin: '',
                    destination: '',
                    date: '',
                    originName: '',
                    destinationName: '',
                  ),
              },
            );
          },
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
