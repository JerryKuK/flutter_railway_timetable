import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_station.dart';

class TransferStationPickerModal extends StatelessWidget {
  final TransferDirection direction;
  final List<TransferStation> transferStations;
  final TransferStation? selected;

  const TransferStationPickerModal({
    super.key,
    required this.direction,
    required this.transferStations,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFDDDDDD),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          _buildHeader(context),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE8ECF0)),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: transferStations.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                thickness: 1,
                color: Color(0xFFF0F2F5),
              ),
              itemBuilder: (context, index) =>
                  _buildItem(context, transferStations[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '選擇轉乘站',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '僅列出可轉乘的車站 · ${direction.firstRailwayType.label}站名 : '
                  '${direction.secondRailwayType.label}站名',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8899AA),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '關閉',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Color(0xFF666666), size: 18),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF0F2F5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, TransferStation station) {
    final theme = RailwayTheme.of(direction.firstRailwayType);
    final isSelected = station == selected;
    return Semantics(
      selected: isSelected,
      child: InkWell(
        onTap: () => Navigator.of(context).pop(station),
        child: Container(
          color: isSelected ? theme.accentSoft : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? theme.accent : const Color(0xFFCCCCCC),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  station.pairName(direction),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                    color:
                        isSelected ? theme.accent : const Color(0xFF2C3E50),
                  ),
                ),
              ),
              if (isSelected) Icon(Icons.check, color: theme.accent, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// 顯示轉乘站選單，回傳旅客選的 [TransferStation]，取消則回傳 null。
Future<TransferStation?> showTransferStationPickerModal(
  BuildContext context, {
  required TransferDirection direction,
  required List<TransferStation> transferStations,
  TransferStation? selected,
}) {
  return showModalBottomSheet<TransferStation>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.66,
      child: TransferStationPickerModal(
        direction: direction,
        transferStations: transferStations,
        selected: selected,
      ),
    ),
  );
}
