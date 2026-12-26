import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/railway_theme.dart';

class TimetableRouteInfoWidget extends StatelessWidget {
  final String originName;
  final String destinationName;
  /// 轉乘結果用來寫明經哪個轉乘站，顯示在日期上面。
  final String? via;
  final String date;
  final String time;
  final RailwayTheme theme;

  const TimetableRouteInfoWidget({
    super.key,
    required this.originName,
    required this.destinationName,
    this.via,
    required this.date,
    required this.time,
    required this.theme,
  });

  String _formatDate(String date) {
    try {
      final d = DateTime.parse(date);
      const weekdays = ['一', '二', '三', '四', '五', '六', '日'];
      final weekday = weekdays[d.weekday - 1];
      return '${date.replaceAll('-', '/')}（$weekday）';
    } catch (_) {
      return date;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                originName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, size: 18, color: theme.accent),
              const SizedBox(width: 8),
              Text(
                destinationName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (via != null)
            Text(
              via!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF8899AA),
              ),
            ),
          Text(
            time.isNotEmpty
                ? '${_formatDate(date)}　出發 $time 後'
                : _formatDate(date),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF8899AA),
            ),
          ),
        ],
      ),
    );
  }
}
