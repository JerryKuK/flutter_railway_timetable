import 'package:json_annotation/json_annotation.dart';

part 'timetable_response_dto.g.dart';

// 後端時刻表端點的回應，只宣告 App 用到的欄位。

// ── 台鐵 GET /api/v1/tra/timetable ─────────────────────────────────────────

@JsonSerializable(fieldRename: FieldRename.snake)
class TraTimetableResponseDto {
  final int total;
  final List<TraTrainDto> trains;

  const TraTimetableResponseDto({required this.total, required this.trains});

  factory TraTimetableResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TraTimetableResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TraTimetableResponseDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TraTrainDto {
  final String trainNo;
  final String trainTypeNameZh;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final TraFaresDto? fares;

  const TraTrainDto({
    required this.trainNo,
    required this.trainTypeNameZh,
    required this.departureTime,
    required this.arrivalTime,
    this.fares,
  });

  factory TraTrainDto.fromJson(Map<String, dynamic> json) =>
      _$TraTrainDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TraTrainDtoToJson(this);
}

@JsonSerializable()
class TraFaresDto {
  final int adult;

  const TraFaresDto({required this.adult});

  factory TraFaresDto.fromJson(Map<String, dynamic> json) =>
      _$TraFaresDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TraFaresDtoToJson(this);
}

// ── 高鐵 GET /api/v1/thsr/timetable ────────────────────────────────────────

@JsonSerializable(fieldRename: FieldRename.snake)
class ThsrTimetableResponseDto {
  final int total;
  final List<ThsrTrainDto> trains;

  const ThsrTimetableResponseDto({required this.total, required this.trains});

  factory ThsrTimetableResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrTimetableResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ThsrTimetableResponseDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ThsrTrainDto {
  final String trainNo;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final ThsrFaresDto? fares;

  const ThsrTrainDto({
    required this.trainNo,
    required this.departureTime,
    required this.arrivalTime,
    this.fares,
  });

  factory ThsrTrainDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrTrainDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ThsrTrainDtoToJson(this);
}

@JsonSerializable()
class ThsrFaresDto {
  final int? unreserved;

  const ThsrFaresDto({this.unreserved});

  factory ThsrFaresDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrFaresDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ThsrFaresDtoToJson(this);
}
