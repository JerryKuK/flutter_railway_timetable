import 'package:flutter_bloc/flutter_bloc.dart';
import '../router/timetable_search.dart';

/// 這次開 App 期間最後一次按下查詢的條件，只留在記憶體；還沒查過時是 null。
/// 台鐵、高鐵、轉乘共用一筆。
class LastSearchCubit extends Cubit<TimetableSearch?> {
  LastSearchCubit() : super(null);

  void remember(TimetableSearch search) => emit(search);
}
