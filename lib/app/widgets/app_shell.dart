import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../core/di/injection.dart';
import '../../core/enums/railway_type.dart';
import '../../core/theme/railway_theme.dart';
import '../../features/home/domain/entity/timetable_search.dart';
import '../../features/home/domain/repository/recent_search_repository.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/home/presentation/bloc/home_state.dart';
import '../../features/timetable/domain/repository/timetable_repository.dart';
import '../../features/transfer/domain/repository/transfer_memory_repository.dart';
import '../../features/transfer/domain/repository/transfer_repository.dart';
import '../../features/transfer/presentation/bloc/transfer_search_bloc.dart';
import '../../features/widget_config/domain/searched_route_recorder.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  static const _tabs = [
    _TabItem(path: '/home', label: '首頁', icon: Icons.home_outlined, activeIcon: Icons.home),
    _TabItem(path: '/timetable', label: '時刻表', icon: Icons.schedule_outlined, activeIcon: Icons.schedule),
    _TabItem(path: '/my-tickets', label: '我的車票', icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number),
    _TabItem(path: '/profile', label: '我的', icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _tabs.indexWhere((t) => location.startsWith(t.path));
    return index < 0 ? 0 : index;
  }

  /// 時刻表分頁顯示查詢結果時跟那一筆查詢（轉乘是第一段的鐵路系統），首頁停在
  /// 轉乘時跟第一段的鐵路系統，其餘跟旅客停的鐵路系統。
  RailwayType _tabBarRailwayType(
      BuildContext context, int currentIndex, HomeState home) {
    final search = GoRouterState.of(context).extra as TimetableSearch?;
    if (search != null) return search.railwayType;
    if (!home.isTransfer || _tabs[currentIndex].path != '/home') {
      return home.railwayType;
    }
    return context
        .watch<TransferSearchBloc>()
        .state
        .selection
        .direction
        .firstRailwayType;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    return MultiBlocProvider(
      providers: [
        // 兩個查詢表單都放在分頁之上：切到其他分頁再回首頁時，停在哪一格、車站、
        // 選過的日期時間、最後一次查詢都還在。
        BlocProvider(
          create: (_) => HomeBloc(
            getIt<RecentSearchRepository>(),
            getIt<TimetableRepository>(),
            getIt<SearchedRouteRecorder>(),
          ),
        ),
        // 建立時就會帶回記憶、取轉乘站清單與車站清單；lazy 讓它等到第一次切到轉乘才建立。
        BlocProvider(
          lazy: true,
          create: (_) => TransferSearchBloc(
            getIt<TransferRepository>(),
            getIt<TransferMemoryRepository>(),
            getIt<TimetableRepository>(),
          ),
        ),
      ],
      child: BlocBuilder<HomeBloc, HomeState>(
        buildWhen: (prev, curr) =>
            prev.railwayType != curr.railwayType ||
            prev.isTransfer != curr.isTransfer,
        builder: (context, home) {
          final theme =
              RailwayTheme.of(_tabBarRailwayType(context, currentIndex, home));
          return Scaffold(
            body: child,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: currentIndex,
              type: BottomNavigationBarType.fixed,
              backgroundColor: const Color(0xEEFFFFFF),
              selectedItemColor: theme.accent,
              unselectedItemColor: const Color(0xFFAABBCC),
              selectedLabelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              elevation: 10,
              onTap: (index) {
                final path = _tabs[index].path;
                context.go(
                  path,
                  extra: path == '/timetable'
                      ? context.read<HomeBloc>().state.lastSearch
                      : null,
                );
              },
              items: _tabs
                  .asMap()
                  .entries
                  .map(
                    (e) => BottomNavigationBarItem(
                      icon: Icon(e.value.icon),
                      activeIcon: Icon(e.value.activeIcon),
                      label: e.value.label,
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}

class _TabItem {
  final String path;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _TabItem({
    required this.path,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
