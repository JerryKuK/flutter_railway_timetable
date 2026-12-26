import 'package:go_router/go_router.dart';
import '../../features/home/presentation/page/home_page.dart';
import '../../features/timetable/presentation/page/timetable_page.dart';
import '../../features/my_tickets/presentation/page/my_tickets_page.dart';
import '../../features/transfer/domain/entity/transfer_query.dart';
import '../../features/transfer/presentation/page/transfer_result_page.dart';
import '../../features/profile/presentation/page/profile_page.dart';
import '../enums/railway_type.dart';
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
          pageBuilder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            final transferQuery = extra?['transferQuery'] as TransferQuery?;
            if (transferQuery != null) {
              return NoTransitionPage(
                child: TransferResultPage(query: transferQuery),
              );
            }
            final origin = extra?['origin'] as String? ?? '';
            final destination = extra?['destination'] as String? ?? '';
            final railwayTypeStr = extra?['railwayType'] as String?;
            final railwayType = railwayTypeStr == null
                ? null
                : RailwayType.values.byName(railwayTypeStr);
            return NoTransitionPage(
              child: TimetablePage(
                origin: origin,
                destination: destination,
                date: extra?['date'] as String? ?? '',
                time: extra?['time'] as String? ?? '',
                originName: extra?['originName'] as String? ?? origin,
                destinationName:
                    extra?['destinationName'] as String? ?? destination,
                railwayType: railwayType,
              ),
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
