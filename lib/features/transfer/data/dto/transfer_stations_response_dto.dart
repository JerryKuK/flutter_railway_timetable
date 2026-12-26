import 'package:json_annotation/json_annotation.dart';

part 'transfer_stations_response_dto.g.dart';

// 後端 GET /api/v1/transfers/stations 的回應，只宣告 App 用到的欄位。

@JsonSerializable(fieldRename: FieldRename.snake)
class TransferStationsResponseDto {
  final List<TransferStationDto> transferStations;

  const TransferStationsResponseDto({required this.transferStations});

  factory TransferStationsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TransferStationsResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TransferStationsResponseDtoToJson(this);
}

@JsonSerializable()
class TransferStationDto {
  final TransferStationSideDto tra;
  final TransferStationSideDto thsr;

  const TransferStationDto({required this.tra, required this.thsr});

  factory TransferStationDto.fromJson(Map<String, dynamic> json) =>
      _$TransferStationDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TransferStationDtoToJson(this);
}

/// 轉乘站在其中一個鐵路系統那一側的車站。
@JsonSerializable(fieldRename: FieldRename.snake)
class TransferStationSideDto {
  final String stationId;
  final String nameZh;

  const TransferStationSideDto({required this.stationId, required this.nameZh});

  factory TransferStationSideDto.fromJson(Map<String, dynamic> json) =>
      _$TransferStationSideDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TransferStationSideDtoToJson(this);
}
