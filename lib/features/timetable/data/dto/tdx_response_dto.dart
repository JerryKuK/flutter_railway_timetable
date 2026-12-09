import 'package:json_annotation/json_annotation.dart';

part 'tdx_response_dto.g.dart';

@JsonSerializable()
class MultilingualName {
  @JsonKey(name: 'Zh_tw')
  final String zhTw;
  @JsonKey(name: 'En')
  final String en;

  const MultilingualName({this.zhTw = '', this.en = ''});

  factory MultilingualName.fromJson(Map<String, dynamic> json) =>
      _$MultilingualNameFromJson(json);

  Map<String, dynamic> toJson() => _$MultilingualNameToJson(this);
}

// ── Station API DTO ────────────────────────────────────────────────────────

@JsonSerializable()
class TdxStationDto {
  @JsonKey(name: 'StationID')
  final String stationId;
  @JsonKey(name: 'StationName')
  final MultilingualName? stationName;
  @JsonKey(name: 'LocationCity')
  final String? city;

  const TdxStationDto({
    this.stationId = '',
    this.stationName,
    this.city,
  });

  factory TdxStationDto.fromJson(Map<String, dynamic> json) =>
      _$TdxStationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TdxStationDtoToJson(this);
}
