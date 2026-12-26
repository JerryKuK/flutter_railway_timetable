import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../bloc/timetable_bloc.dart';
import '../bloc/timetable_event.dart';
import '../bloc/timetable_state.dart';
import '../../domain/entity/train.dart';
import '../widget/train_card_widget.dart';
import '../widget/timetable_empty_state_widget.dart';
import '../widget/timetable_error_widget.dart';
import '../widget/timetable_header_widget.dart';
import '../widget/timetable_route_info_widget.dart';
import '../../../../core/cubit/railway_type_cubit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../domain/repository/timetable_repository.dart';
import '../../domain/repository/thsr_timetable_repository.dart';
import '../../domain/usecase/get_daily_timetable_use_case.dart';
class TimetablePage extends StatelessWidget {
  final String origin;
  final String destination;
  final String date;
  final String time;
  final String originName;
  final String destinationName;

  /// 這筆查詢的鐵路系統；還沒查過就進來時是 null，頁首跟旅客停的鐵路系統。
  final RailwayType? railwayType;

  const TimetablePage({
    super.key,
    required this.origin,
    required this.destination,
    required this.date,
    this.time = '',
    required this.originName,
    required this.destinationName,
    this.railwayType,
  });

  @override
  Widget build(BuildContext context) {
    final isHsr = railwayType == RailwayType.hsr;
    final repo = isHsr
        ? getIt<ThsrTimetableRepository>()
        : getIt<TimetableRepository>();

    return BlocProvider(
      create: (_) => TimetableBloc(GetDailyTimetableUseCase(repo))
        ..add(TimetableEvent.load(
          origin: origin,
          destination: destination,
          date: date,
          time: time.isEmpty ? null : time,
        )),
      child: _TimetableView(
        originName: originName,
        destinationName: destinationName,
        date: date,
        time: time,
        searchedType: railwayType,
      ),
    );
  }
}

class _TimetableView extends StatelessWidget {
  final String originName;
  final String destinationName;
  final String date;
  final String time;
  final RailwayType? searchedType;

  const _TimetableView({
    required this.originName,
    required this.destinationName,
    required this.date,
    required this.time,
    required this.searchedType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RailwayTypeCubit, RailwayType>(
      builder: (context, currentType) {
        final railwayType = searchedType ?? currentType;
        final isHsr = railwayType == RailwayType.hsr;
        final theme = RailwayTheme.of(railwayType);
        return Scaffold(
          backgroundColor: const Color(0xFFEEF4FB),
          body: BlocBuilder<TimetableBloc, TimetableState>(
            builder: (context, state) {
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                      child: TimetableHeaderWidget(
                    title: isHsr ? '高鐵時刻表' : '台鐵時刻表',
                    subtitle: isHsr ? 'HSR Timetable' : 'Train Timetable',
                    theme: theme,
                  )),
                  SliverToBoxAdapter(
                      child: TimetableRouteInfoWidget(
                    originName: originName,
                    destinationName: destinationName,
                    date: date,
                    time: time,
                    theme: theme,
                  )),
                  state.map(
                    initial: (_) =>
                        const SliverToBoxAdapter(child: SizedBox()),
                    loading: (_) => const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    loaded: (s) => SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      sliver: PagedSliverList<int, Train>(
                        state: s.paging,
                        fetchNextPage: () => context
                            .read<TimetableBloc>()
                            .add(const TimetableEvent.loadNextPage()),
                        builderDelegate: PagedChildBuilderDelegate<Train>(
                          itemBuilder: (ctx, train, i) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TrainCardWidget(train: train),
                          ),
                          newPageErrorIndicatorBuilder: (ctx) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              children: [
                                Text(
                                  '載入失敗：${s.paging.error}',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () => context
                                      .read<TimetableBloc>()
                                      .add(const TimetableEvent.loadNextPage()),
                                  child: const Text('重試'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    empty: (_) => SliverFillRemaining(
                      child: TimetableEmptyStateWidget(
                        onRetry: () => context.go('/home'),
                        theme: theme,
                      ),
                    ),
                    unavailable: (_) => SliverFillRemaining(
                      child: TimetableEmptyStateWidget(
                        onRetry: () => context.go('/home'),
                        theme: theme,
                        title: '這天的時刻表尚未提供',
                        message: '請嘗試更換比較近的日期',
                      ),
                    ),
                    error: (e) => SliverFillRemaining(
                      child: TimetableErrorWidget(
                        message: e.message,
                        onRetry: () => context
                            .read<TimetableBloc>()
                            .add(const TimetableEvent.retry()),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
