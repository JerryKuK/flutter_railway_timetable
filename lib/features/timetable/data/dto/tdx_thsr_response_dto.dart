import 'package:json_annotation/json_annotation.dart';

part 'tdx_thsr_response_dto.g.dart';

// ── THSR Station DTO ───────────────────────────────────────────────────────

@JsonSerializable()
class TdxThsrStationDto {
  @JsonKey(name: 'StationID')
  final String stationId;
  @JsonKey(name: 'StationName')
  final TdxThsrMultilingualName? stationName;

  const TdxThsrStationDto({this.stationId = '', this.stationName});

  factory TdxThsrStationDto.fromJson(Map<String, dynamic> json) =>
      _$TdxThsrStationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TdxThsrStationDtoToJson(this);
}

@JsonSerializable()
class TdxThsrMultilingualName {
  @JsonKey(name: 'Zh_tw')
  final String zhTw;
  @JsonKey(name: 'En')
  final String en;

  const TdxThsrMultilingualName({this.zhTw = '', this.en = ''});

  factory TdxThsrMultilingualName.fromJson(Map<String, dynamic> json) =>
      _$TdxThsrMultilingualNameFromJson(json);

  Map<String, dynamic> toJson() => _$TdxThsrMultilingualNameToJson(this);
}
