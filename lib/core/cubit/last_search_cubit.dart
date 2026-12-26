import 'package:flutter_bloc/flutter_bloc.dart';

/// 這次開 App 期間最後一次按下查詢的條件，只留在記憶體；還沒查過時是 null。
/// 內容就是帶給時刻表分頁的 `extra`，台鐵、高鐵、轉乘共用一筆。
class LastSearchCubit extends Cubit<Map<String, dynamic>?> {
  LastSearchCubit() : super(null);

  void remember(Map<String, dynamic> search) => emit(search);
}
