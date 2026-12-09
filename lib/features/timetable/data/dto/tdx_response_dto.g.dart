// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tdx_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MultilingualName _$MultilingualNameFromJson(Map<String, dynamic> json) =>
    MultilingualName(
      zhTw: json['Zh_tw'] as String? ?? '',
      en: json['En'] as String? ?? '',
    );

Map<String, dynamic> _$MultilingualNameToJson(MultilingualName instance) =>
    <String, dynamic>{'Zh_tw': instance.zhTw, 'En': instance.en};

TdxStationDto _$TdxStationDtoFromJson(Map<String, dynamic> json) =>
    TdxStationDto(
      stationId: json['StationID'] as String? ?? '',
      stationName:
          json['StationName'] == null
              ? null
              : MultilingualName.fromJson(
                json['StationName'] as Map<String, dynamic>,
              ),
      city: json['LocationCity'] as String?,
    );

Map<String, dynamic> _$TdxStationDtoToJson(TdxStationDto instance) =>
    <String, dynamic>{
      'StationID': instance.stationId,
      'StationName': instance.stationName,
      'LocationCity': instance.city,
    };
