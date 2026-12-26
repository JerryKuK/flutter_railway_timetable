// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_stations_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TransferStationsResponseDto _$TransferStationsResponseDtoFromJson(
  Map<String, dynamic> json,
) => TransferStationsResponseDto(
  transferStations:
      (json['transfer_stations'] as List<dynamic>)
          .map((e) => TransferStationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$TransferStationsResponseDtoToJson(
  TransferStationsResponseDto instance,
) => <String, dynamic>{'transfer_stations': instance.transferStations};

TransferStationDto _$TransferStationDtoFromJson(Map<String, dynamic> json) =>
    TransferStationDto(
      tra: TransferStationSideDto.fromJson(json['tra'] as Map<String, dynamic>),
      thsr: TransferStationSideDto.fromJson(
        json['thsr'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$TransferStationDtoToJson(TransferStationDto instance) =>
    <String, dynamic>{'tra': instance.tra, 'thsr': instance.thsr};

TransferStationSideDto _$TransferStationSideDtoFromJson(
  Map<String, dynamic> json,
) => TransferStationSideDto(
  stationId: json['station_id'] as String,
  nameZh: json['name_zh'] as String,
);

Map<String, dynamic> _$TransferStationSideDtoToJson(
  TransferStationSideDto instance,
) => <String, dynamic>{
  'station_id': instance.stationId,
  'name_zh': instance.nameZh,
};
