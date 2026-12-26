import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../../timetable/domain/entity/train.dart';
import '../../domain/entity/transfer_first_leg.dart';
import '../../domain/entity/transfer_query.dart';

const _textColor = Color(0xFF2C3E50);
const _mutedColor = Color(0xFF8899AA);

/// 一個第一段的班次，展開後列出在轉乘站接得上的第二段。
class TransferFirstLegCardWidget extends StatelessWidget {
  final TransferQuery query;
  final TransferFirstLeg firstLeg;
  final bool isExpanded;
  final VoidCallback onToggle;

  const TransferFirstLegCardWidget({
    super.key,
    required this.query,
    required this.firstLeg,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final direction = query.direction;
    final firstTheme = RailwayTheme.of(direction.firstRailwayType);
    final secondTheme = RailwayTheme.of(direction.secondRailwayType);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xEEFFFFFF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFirstLeg(firstTheme),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE0E8F0)),
          if (firstLeg.secondLegs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Text(
                '3 小時內沒有接得上的班次',
                style: TextStyle(fontSize: 13, color: _mutedColor),
              ),
            )
          else ...[
            _buildToggle(secondTheme),
            if (isExpanded) _buildSecondLegs(secondTheme),
          ],
        ],
      ),
    );
  }

  Widget _buildFirstLeg(RailwayTheme theme) {
    final train = firstLeg.train;
    final transferName = query.transferStation
        .side(query.direction.firstRailwayType)
        .stationName;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _trainName(train),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textColor,
                  ),
                ),
              ),
              if (train.fare != null) _buildFare(train.fare!, theme),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildStop(train.departureTime, query.departure.stationName,
                  CrossAxisAlignment.start),
              Expanded(
                child: Text(
                  '─── ${train.travelTime} ───',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: theme.accent),
                ),
              ),
              _buildStop(
                  train.arrivalTime, transferName, CrossAxisAlignment.end),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStop(
      String time, String stationName, CrossAxisAlignment alignment) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          time,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _textColor,
          ),
        ),
        Text(
          stationName,
          style: const TextStyle(fontSize: 11, color: _mutedColor),
        ),
      ],
    );
  }

  Widget _buildToggle(RailwayTheme theme) {
    final secondRailwayType = query.direction.secondRailwayType;
    final transferName =
        query.transferStation.side(secondRailwayType).stationName;
    return Semantics(
      button: true,
      expanded: isExpanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: Container(
          color: isExpanded ? theme.accentSoft : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '$transferName 轉乘${secondRailwayType.label} · '
                  '最近 ${firstLeg.secondLegs.length} 班',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.accent,
                  ),
                ),
              ),
              Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: 20,
                color: theme.accent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondLegs(RailwayTheme theme) {
    return Container(
      color: theme.accentSoft,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Column(
        children: [
          for (final secondLeg in firstLeg.secondLegs)
            _buildSecondLeg(secondLeg, theme),
        ],
      ),
    );
  }

  Widget _buildSecondLeg(TransferSecondLeg secondLeg, RailwayTheme theme) {
    final train = secondLeg.train;
    final transferName = query.transferStation
        .side(query.direction.secondRailwayType)
        .stationName;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x0F0F172A))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${train.departureTime} → ${train.arrivalTime}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _textColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '轉乘 ${secondLeg.transferMinutes} 分',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$transferName → ${query.arrival.stationName} · '
                  '${_trainName(train)}',
                  style: const TextStyle(fontSize: 11, color: _mutedColor),
                ),
              ],
            ),
          ),
          if (train.fare != null) ...[
            const SizedBox(width: 10),
            _buildFare(train.fare!, theme),
          ],
        ],
      ),
    );
  }

  Widget _buildFare(int fare, RailwayTheme theme) => Text(
        'NT\$ $fare',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: theme.accent,
        ),
      );

  String _trainName(Train train) => '${train.trainTypeName}  #${train.trainNo}';
}
