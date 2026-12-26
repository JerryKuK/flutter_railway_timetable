import 'package:flutter_bloc/flutter_bloc.dart';

/// 這次開 App 期間旅客在首頁選過的日期與時間，只留在記憶體；都沒改過時是 null。
/// 台鐵、高鐵、轉乘三格共用。
class PickedDateTimeCubit extends Cubit<({String date, String time})?> {
  PickedDateTimeCubit() : super(null);

  void pick({required String date, required String time}) =>
      emit((date: date, time: time));
}
