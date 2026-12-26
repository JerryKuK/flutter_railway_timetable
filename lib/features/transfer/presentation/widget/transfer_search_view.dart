import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../../home/presentation/widget/date_time_row_widget.dart';
import '../../../home/presentation/widget/railway_type_segment_widget.dart';
import '../../../home/presentation/widget/station_input_widget.dart';
import '../bloc/transfer_search_bloc.dart';
import '../bloc/transfer_search_event.dart';
import '../bloc/transfer_search_state.dart';
import 'transfer_station_picker_modal.dart';

/// 首頁分頁在「轉乘」那一格時的內容。日期與時間跟台鐵、高鐵的查詢共用，由首頁帶進來。
class TransferSearchView extends StatelessWidget {
  final String date;
  final String time;
  final ValueChanged<String> onDateChanged;
  final ValueChanged<String> onTimeChanged;
  final ValueChanged<RailwayType> onRailwayTypeSelected;

  const TransferSearchView({
    super.key,
    required this.date,
    required this.time,
    required this.onDateChanged,
    required this.onTimeChanged,
    required this.onRailwayTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransferSearchBloc, TransferSearchState>(
      builder: (context, state) {
        final theme = RailwayTheme.of(state.direction.firstLeg);
        return Scaffold(
          backgroundColor: const Color(0xFFEEF4FB),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopSection(state, theme),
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
                      _buildSearchButton(),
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

  Widget _buildTopSection(TransferSearchState state, RailwayTheme theme) {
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
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.train, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Text(
                state.direction.label,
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
    final first = state.direction.firstLeg.label;
    final second = state.direction.secondLeg.label;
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
            stationName: state.departureStation,
            dotColor: const Color(0xFF4A90D9),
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
            stationName: state.arrivalStation,
            dotColor: const Color(0xFFE74C3C),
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
          state.transferStation?.pairName(state.direction) ?? '請選擇',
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

  Future<void> _openTransferStationPicker(
      BuildContext context, TransferSearchState state) async {
    final bloc = context.read<TransferSearchBloc>();
    final selected = await showTransferStationPickerModal(
      context,
      direction: state.direction,
      transferStations: state.transferStations,
      selected: state.transferStation,
    );
    if (selected != null) {
      bloc.add(TransferSearchEvent.selectTransferStation(selected));
    }
  }

  /// 還不能查詢，按鈕固定停用。
  Widget _buildSearchButton() {
    return Semantics(
      button: true,
      enabled: false,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFFB8C4D0),
          borderRadius: BorderRadius.circular(27),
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
    );
  }
}
