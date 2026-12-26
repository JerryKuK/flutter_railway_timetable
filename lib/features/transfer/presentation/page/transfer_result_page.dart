import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../../timetable/presentation/widget/timetable_empty_state_widget.dart';
import '../../../timetable/presentation/widget/timetable_error_widget.dart';
import '../../../timetable/presentation/widget/timetable_header_widget.dart';
import '../../../timetable/presentation/widget/timetable_route_info_widget.dart';
import '../../domain/entity/transfer_first_leg.dart';
import '../../domain/entity/transfer_query.dart';
import '../../domain/repository/transfer_repository.dart';
import '../bloc/transfer_result_bloc.dart';
import '../bloc/transfer_result_event.dart';
import '../bloc/transfer_result_state.dart';
import '../widget/transfer_first_leg_card_widget.dart';

/// 時刻表分頁在轉乘查詢之後的內容。
class TransferResultPage extends StatelessWidget {
  final TransferQuery query;

  const TransferResultPage({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TransferResultBloc(getIt<TransferRepository>())
        ..add(TransferResultEvent.load(query)),
      child: _TransferResultView(query: query),
    );
  }
}

class _TransferResultView extends StatelessWidget {
  final TransferQuery query;

  const _TransferResultView({required this.query});

  @override
  Widget build(BuildContext context) {
    final theme = RailwayTheme.of(query.direction.firstRailwayType);
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FB),
      body: BlocBuilder<TransferResultBloc, TransferResultState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: TimetableHeaderWidget(
                  title: '時刻表',
                  subtitle: query.direction.label,
                  theme: theme,
                ),
              ),
              SliverToBoxAdapter(
                child: TimetableRouteInfoWidget(
                  originName: query.departure.stationName,
                  destinationName: query.arrival.stationName,
                  via: '經 ${query.transferStation.pairName(query.direction)} 轉乘',
                  date: query.date,
                  time: query.time,
                  theme: theme,
                ),
              ),
              state.map(
                initial: (_) => const SliverToBoxAdapter(child: SizedBox()),
                loading: (_) => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                loaded: (s) => _buildFirstLegs(context, s),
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
                        .read<TransferResultBloc>()
                        .add(const TransferResultEvent.retry()),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFirstLegs(BuildContext context, TransferResultLoaded state) {
    final bloc = context.read<TransferResultBloc>();
    void fetchNextPage() => bloc.add(const TransferResultEvent.loadNextPage());
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      sliver: PagedSliverList<int, TransferFirstLeg>(
        state: state.paging,
        fetchNextPage: fetchNextPage,
        builderDelegate: PagedChildBuilderDelegate<TransferFirstLeg>(
          itemBuilder: (context, firstLeg, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TransferFirstLegCardWidget(
              query: query,
              firstLeg: firstLeg,
              isExpanded: state.expandedIndex == i,
              onToggle: () => bloc.add(TransferResultEvent.toggleFirstLeg(i)),
            ),
          ),
          newPageErrorIndicatorBuilder: (context) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  '載入失敗：${state.paging.error}',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: fetchNextPage,
                  child: const Text('重試'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
