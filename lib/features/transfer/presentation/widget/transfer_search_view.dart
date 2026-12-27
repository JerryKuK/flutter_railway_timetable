import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/cubit/last_search_cubit.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/router/timetable_search.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../../home/presentation/widget/date_time_row_widget.dart';
import '../../../home/presentation/widget/railway_type_segment_widget.dart';
import '../../../home/presentation/widget/station_input_widget.dart';
import '../../../home/presentation/widget/station_picker_modal.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../domain/entity/transfer_query.dart';
import '../../domain/entity/transfer_selection.dart';
import '../bloc/transfer_search_bloc.dart';
import '../bloc/transfer_search_event.dart';
import '../bloc/transfer_search_state.dart';
import 'transfer_direction_segment_widget.dart';
import 'transfer_station_picker_modal.dart';

/// 首頁分頁在「轉乘」那一格時的內容。
/// 日期、時間與車站清單跟台鐵、高鐵的查詢共用，由首頁帶進來。
class TransferSearchView extends StatelessWidget {
  final String date;
  final String time;
  final List<Station> traStations;
  final List<Station> hsrStations;
  final bool isLoadingStations;
  final String? stationsError;
  final VoidCallback onStationsRetry;
  final ValueChanged<String> onDateChanged;
  final ValueChanged<String> onTimeChanged;
  final ValueChanged<RailwayType> onRailwayTypeSelected;

  const TransferSearchView({
    super.key,
    required this.date,
    required this.time,
    required this.traStations,
    required this.hsrStations,
    required this.isLoadingStations,
    required this.stationsError,
    required this.onStationsRetry,
    required this.onDateChanged,
    required this.onTimeChanged,
    required this.onRailwayTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransferSearchBloc, TransferSearchState>(
      builder: (context, state) {
        final theme =
            RailwayTheme.of(state.selection.direction.firstRailwayType);
        return Scaffold(
          backgroundColor: const Color(0xFFEEF4FB),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopSection(context, state.selection, theme),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildStationCard(context, state, theme),
                      const SizedBox(height: 16),
                      DateTimeRowWidget(
                        date: date,
                        time: time,
                        onDateChanged: onDateChanged,
                        onTimeChanged: onTimeChanged,
                      ),
                      const SizedBox(height: 16),
                      _buildSearchButton(context, state.selection, theme),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopSection(
      BuildContext context, TransferSelection selection, RailwayTheme theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: theme.headerGradient,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
      child: Column(
        children: [
          RailwayTypeSegmentWidget(
            value: null,
            accent: theme.accent,
            onChanged: onRailwayTypeSelected,
            onTransferSelected: () {},
          ),
          const SizedBox(height: 10),
          TransferDirectionSegmentWidget(
            value: selection.direction,
            onChanged: (direction) => context
                .read<TransferSearchBloc>()
                .add(TransferSearchEvent.changeDirection(direction)),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.train, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Text(
                selection.direction.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStationCard(
      BuildContext context, TransferSearchState state, RailwayTheme theme) {
    final selection = state.selection;
    final first = selection.direction.firstRailwayType.label;
    final second = selection.direction.secondRailwayType.label;
    const divider = Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, thickness: 1, color: Color(0xFFE0E8F0)),
    );
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xEEFFFFFF),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10244878),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          StationInputWidget(
            label: '出發站（$first）',
            stationName: selection.departure.stationName,
            dotColor: const Color(0xFF4A90D9),
            onTap: () =>
                _openStationPicker(context, selection, isDeparture: true),
          ),
          divider,
          StationInputWidget(
            label: '轉乘站（$first站 : $second站）',
            stationName: _transferStationText(state),
            dotColor: theme.accent,
            onTap: _transferStationTap(context, state),
          ),
          divider,
          StationInputWidget(
            label: '到達站（$second）',
            stationName: selection.arrival.stationName,
            dotColor: const Color(0xFFE74C3C),
            onTap: () =>
                _openStationPicker(context, selection, isDeparture: false),
          ),
        ],
      ),
    );
  }

  String _transferStationText(TransferSearchState state) =>
      switch (state.transferStationsStatus) {
        TransferStationsStatus.loading => '載入中…',
        TransferStationsStatus.failed => '載入失敗，點此重試',
        TransferStationsStatus.loaded =>
          state.selection.transferStation
                  ?.pairName(state.selection.direction) ??
              '請選擇',
      };

  VoidCallback? _transferStationTap(
          BuildContext context, TransferSearchState state) =>
      switch (state.transferStationsStatus) {
        TransferStationsStatus.loading => null,
        TransferStationsStatus.failed => () => context
            .read<TransferSearchBloc>()
            .add(const TransferSearchEvent.loadTransferStations()),
        TransferStationsStatus.loaded => () =>
            _openTransferStationPicker(context, state),
      };

  Future<void> _openStationPicker(
    BuildContext context,
    TransferSelection selection, {
    required bool isDeparture,
  }) async {
    final bloc = context.read<TransferSearchBloc>();
    final direction = selection.direction;
    final railwayType = isDeparture
        ? direction.firstRailwayType
        : direction.secondRailwayType;
    final isHsr = railwayType == RailwayType.hsr;
    final selected = await showStationPickerModal(
      context,
      title: isDeparture ? '選擇出發站' : '選擇到達站',
      stations: isHsr ? hsrStations : traStations,
      railwayType: railwayType,
      selectedStationId:
          (isDeparture ? selection.departure : selection.arrival).stationId,
      isLoading: isLoadingStations,
      errorMessage: stationsError,
      onRetry: () {
        Navigator.of(context).pop();
        onStationsRetry();
      },
    );
    if (selected != null) {
      bloc.add(isDeparture
          ? TransferSearchEvent.selectDepartureStation(selected)
          : TransferSearchEvent.selectArrivalStation(selected));
    }
  }

  Future<void> _openTransferStationPicker(
      BuildContext context, TransferSearchState state) async {
    final bloc = context.read<TransferSearchBloc>();
    final selected = await showTransferStationPickerModal(
      context,
      direction: state.selection.direction,
      transferStations: state.transferStations,
      selected: state.selection.transferStation,
    );
    if (selected != null) {
      bloc.add(TransferSearchEvent.selectTransferStation(selected));
    }
  }

  Widget _buildSearchButton(
      BuildContext context, TransferSelection selection, RailwayTheme theme) {
    final canSearch = selection.canSearch;
    final message = selection.searchBlock?.message ??
        (stationsError != null && !selection.hasStationIds
            ? '車站清單載入失敗，點出發站或到達站可重試'
            : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          enabled: canSearch,
          child: GestureDetector(
            onTap: canSearch ? () => _onSearch(context, selection) : null,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: canSearch ? null : const Color(0xFFB8C4D0),
                gradient: canSearch
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [theme.headerGradient.first, theme.accent],
                      )
                    : null,
                borderRadius: BorderRadius.circular(27),
                boxShadow: canSearch
                    ? [
                        BoxShadow(
                          color: theme.accent.withValues(alpha: 0.38),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '查詢轉乘班次',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFFE74C3C)),
          ),
        ],
      ],
    );
  }

  /// 送出查詢的唯一入口，只在能查的時候呼叫。
  void _onSearch(BuildContext context, TransferSelection selection) {
    final search = TimetableSearch.transfer(TransferQuery(
      direction: selection.direction,
      departure: selection.departure,
      transferStation: selection.transferStation!,
      arrival: selection.arrival,
      date: date.replaceAll('/', '-'),
      time: time,
    ));
    context.read<LastSearchCubit>().remember(search);
    context.go('/timetable', extra: search);
  }
}
