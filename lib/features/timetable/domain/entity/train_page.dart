import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/domain/entity/train.dart';

part 'train_page.freezed.dart';

/// 班次查詢的一頁：這一頁的班次，加上符合條件的班次總數。
@freezed
abstract class TrainPage with _$TrainPage {
  const factory TrainPage({
    required List<Train> trains,
    required int total,
  }) = _TrainPage;
}
