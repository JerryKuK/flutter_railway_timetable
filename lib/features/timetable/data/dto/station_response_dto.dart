import 'package:json_annotation/json_annotation.dart';

part 'station_response_dto.g.dart';

// 後端車站端點的回應，只宣告 App 用到的欄位。

// ── 台鐵 GET /api/v1/tra/stations ──────────────────────────────────────────

@JsonSerializable()
class TraStationsResponseDto {
  final List<TraStationDto> stations;

  const TraStationsResponseDto({required this.stations});

  factory TraStationsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TraStationsResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TraStationsResponseDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class TraStationDto {
  final String stationId;
  final String nameZh;

  /// 車站所在的縣市；後端推不出來時是空字串。
  final String city;

  const TraStationDto({
    required this.stationId,
    required this.nameZh,
    required this.city,
  });

  factory TraStationDto.fromJson(Map<String, dynamic> json) =>
      _$TraStationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TraStationDtoToJson(this);
}

// ── 高鐵 GET /api/v1/thsr/stations ─────────────────────────────────────────

@JsonSerializable()
class ThsrStationsResponseDto {
  final List<ThsrStationDto> stations;

  const ThsrStationsResponseDto({required this.stations});

  factory ThsrStationsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrStationsResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ThsrStationsResponseDtoToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ThsrStationDto {
  final String stationId;
  final String nameZh;

  /// 車站所在的縣市；後端取不出來、或後端版本還沒提供這個欄位時是空字串。
  @JsonKey(defaultValue: '')
  final String city;

  const ThsrStationDto({
    required this.stationId,
    required this.nameZh,
    required this.city,
  });

  factory ThsrStationDto.fromJson(Map<String, dynamic> json) =>
      _$ThsrStationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ThsrStationDtoToJson(this);
}
