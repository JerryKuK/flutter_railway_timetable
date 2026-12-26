import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/transfer/domain/entity/transfer_query.dart';
import '../../features/transfer/domain/repository/transfer_memory_repository.dart';
import '../../features/transfer/domain/repository/transfer_repository.dart';
import '../../features/transfer/presentation/bloc/transfer_search_bloc.dart';
import '../cubit/last_search_cubit.dart';
import '../cubit/picked_date_time_cubit.dart';
import '../cubit/railway_type_cubit.dart';
import '../cubit/transfer_segment_cubit.dart';
import '../di/injection.dart';
import '../enums/railway_type.dart';
import '../theme/railway_theme.dart';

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
      BuildContext context, int currentIndex, RailwayType railwayType) {
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final transferQuery = extra?['transferQuery'] as TransferQuery?;
    if (transferQuery != null) return transferQuery.direction.firstLeg;
    final searchedType = extra?['railwayType'] as String?;
    if (searchedType != null) return RailwayType.values.byName(searchedType);
    final isTransfer = context.watch<TransferSegmentCubit>().state;
    if (!isTransfer || _tabs[currentIndex].path != '/home') return railwayType;
    return context.watch<TransferSearchBloc>().state.selection.direction.firstLeg;
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RailwayTypeCubit()),
        BlocProvider(create: (_) => TransferSegmentCubit()),
        BlocProvider(create: (_) => PickedDateTimeCubit()),
        BlocProvider(create: (_) => LastSearchCubit()),
        // 放在分頁之上，切到其他分頁再回首頁時方向與三個車站都還在。
        // 建立時就會帶回記憶並取轉乘站清單；lazy 讓它等到第一次切到轉乘才建立。
        BlocProvider(
          lazy: true,
          create: (_) => TransferSearchBloc(
            getIt<TransferRepository>(),
            getIt<TransferMemoryRepository>(),
          ),
        ),
      ],
      child: BlocBuilder<RailwayTypeCubit, RailwayType>(
        builder: (context, railwayType) {
          final theme = RailwayTheme.of(
              _tabBarRailwayType(context, currentIndex, railwayType));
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
                      ? context.read<LastSearchCubit>().state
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
