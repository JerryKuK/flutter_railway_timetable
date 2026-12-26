import 'package:json_annotation/json_annotation.dart';
import '../../../timetable/data/dto/timetable_response_dto.dart';

part 'transfer_timetable_response_dto.g.dart';

// 後端轉乘時刻表端點的回應，只宣告 App 用到的欄位。
// 第一段與第二段的欄位跟各自鐵路系統的時刻表班次相同，所以繼承那邊的 DTO。

// ── 台鐵轉乘高鐵 GET /api/v1/transfers/tra-to-thsr/timetable ───────────────

@JsonSerializable(fieldRename: FieldRename.snake)
class TraToThsrTimetableResponseDto {
  final int total;
  final List<TraFirstLegDto> trains;

  const TraToThsrTimetableResponseDto({
    required this.total,
    required this.trains,
  });

  factory TraToThsrTimetableResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TraToThsrTimetableResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TraToThsrTimetableResponseDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TraFirstLegDto extends TraTrainDto {
  final List<ThsrSecondLegDto> secondLegs;

  const TraFirstLegDto({
    required super.trainNo,
    required super.trainTypeNameZh,
    required super.departureTime,
    required super.arrivalTime,
    super.fares,
    required this.secondLegs,
  });

  factory TraFirstLegDto.fromJson(Map<String, dynamic> json) =>
      _$TraFirstLegDtoFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$TraFirstLegDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ThsrSecondLegDto extends ThsrTrainDto {
  final int transferMinutes;

  const ThsrSecondLegDto({
    required super.trainNo,
    required super.departureTime,
    required super.arrivalTime,
    super.fares,
    required this.transferMinutes,
  });

  factory ThsrSecondLegDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrSecondLegDtoFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$ThsrSecondLegDtoToJson(this);
}

// ── 高鐵轉乘台鐵 GET /api/v1/transfers/thsr-to-tra/timetable ───────────────

@JsonSerializable(fieldRename: FieldRename.snake)
class ThsrToTraTimetableResponseDto {
  final int total;
  final List<ThsrFirstLegDto> trains;

  const ThsrToTraTimetableResponseDto({
    required this.total,
    required this.trains,
  });

  factory ThsrToTraTimetableResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrToTraTimetableResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ThsrToTraTimetableResponseDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ThsrFirstLegDto extends ThsrTrainDto {
  final List<TraSecondLegDto> secondLegs;

  const ThsrFirstLegDto({
    required super.trainNo,
    required super.departureTime,
    required super.arrivalTime,
    super.fares,
    required this.secondLegs,
  });

  factory ThsrFirstLegDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrFirstLegDtoFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$ThsrFirstLegDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TraSecondLegDto extends TraTrainDto {
  final int transferMinutes;

  const TraSecondLegDto({
    required super.trainNo,
    required super.trainTypeNameZh,
    required super.departureTime,
    required super.arrivalTime,
    super.fares,
    required this.transferMinutes,
  });

  factory TraSecondLegDto.fromJson(Map<String, dynamic> json) =>
      _$TraSecondLegDtoFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$TraSecondLegDtoToJson(this);
}
