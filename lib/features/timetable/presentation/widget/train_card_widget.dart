import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/entity/train.dart';

class TrainCardWidget extends StatelessWidget {
  final Train train;

  const TrainCardWidget({super.key, required this.train});

  Widget _dot(Color color) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // 上排：車種車次與票價
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${train.trainTypeName}  #${train.trainNo}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              if (train.fare != null)
                Text(
                  'NT\$ ${train.fare}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A90D9),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // 中排：出發時間｜行車時間｜到達時間
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _dot(const Color(0xFF4A90D9)),
                  const SizedBox(width: 6),
                  Text(
                    train.departureTime,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ],
              ),
              Text(
                '─── ${train.travelTime} ───',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8899AA),
                ),
              ),
              Row(
                children: [
                  Text(
                    train.arrivalTime,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _dot(const Color(0xFFD93C15)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
