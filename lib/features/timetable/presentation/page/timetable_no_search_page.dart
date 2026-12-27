import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/theme/railway_theme.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../home/presentation/bloc/home_state.dart';
import '../widget/timetable_header_widget.dart';

/// 這次開 App 還沒查過就進時刻表分頁時的畫面：只有提示，不查詢。
class TimetableNoSearchPage extends StatelessWidget {
  const TimetableNoSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeBloc, HomeState, RailwayType>(
      selector: (state) => state.railwayType,
      builder: (context, railwayType) {
        final isHsr = railwayType == RailwayType.hsr;
        return Scaffold(
          backgroundColor: const Color(0xFFEEF4FB),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TimetableHeaderWidget(
                title: isHsr ? '高鐵時刻表' : '台鐵時刻表',
                subtitle: isHsr ? 'HSR Timetable' : 'Train Timetable',
                theme: RailwayTheme.of(railwayType),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    '還沒有查詢，請先到首頁選擇車站',
                    style: TextStyle(fontSize: 13, color: Color(0xFF8899AA)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
