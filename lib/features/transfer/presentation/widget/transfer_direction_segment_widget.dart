import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../domain/entity/transfer_direction.dart';

class TransferDirectionSegmentWidget extends StatelessWidget {
  final TransferDirection value;
  final ValueChanged<TransferDirection> onChanged;

  const TransferDirectionSegmentWidget({
    super.key,
    required this.value,
    required this.onChanged,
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
          for (final direction in TransferDirection.values)
            _buildSegment(direction),
        ],
      ),
    );
  }

  Widget _buildSegment(TransferDirection direction) {
    final isSelected = direction == value;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: GestureDetector(
          onTap: () => onChanged(direction),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: isSelected
                  ? const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              '${direction.firstRailwayType.label} → '
              '${direction.secondRailwayType.label}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: isSelected
                    ? RailwayTheme.of(direction.firstRailwayType).accent
                    : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
