import 'package:material_ui/material_ui.dart';
import '../../../../core/enums/railway_type.dart';

class RailwayTypeSegmentWidget extends StatelessWidget {
  /// 目前的鐵路系統；null 表示在「轉乘」那一格。
  final RailwayType? value;

  /// 選中那一格的文字顏色。
  final Color accent;
  final ValueChanged<RailwayType> onChanged;
  final VoidCallback onTransferSelected;

  const RailwayTypeSegmentWidget({
    super.key,
    required this.value,
    required this.accent,
    required this.onChanged,
    required this.onTransferSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final type in RailwayType.values)
            _buildSegment(
              label: type.label,
              subLabel: type == RailwayType.hsr ? 'HSR' : 'Rail',
              isSelected: type == value,
              onTap: () => onChanged(type),
            ),
          _buildSegment(
            label: '轉乘',
            subLabel: '⇄',
            isSelected: value == null,
            onTap: onTransferSelected,
          ),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required String label,
    required String subLabel,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 38,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: isSelected
                      ? accent
                      : Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                subLabel,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: isSelected
                      ? accent.withValues(alpha: 0.55)
                      : Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
