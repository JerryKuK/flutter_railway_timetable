import 'package:flutter_bloc/flutter_bloc.dart';

/// 這次開 App 期間首頁是不是停在「轉乘」那一格，只留在記憶體。
///
/// 轉乘不是鐵路系統，旅客原本停的鐵路系統仍由 RailwayTypeCubit 記著。
class TransferSegmentCubit extends Cubit<bool> {
  TransferSegmentCubit() : super(false);

  void setActive(bool active) => emit(active);
}
