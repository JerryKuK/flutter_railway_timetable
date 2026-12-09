// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tdx_thsr_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TdxThsrStationDto _$TdxThsrStationDtoFromJson(Map<String, dynamic> json) =>
    TdxThsrStationDto(
      stationId: json['StationID'] as String? ?? '',
      stationName:
          json['StationName'] == null
              ? null
              : TdxThsrMultilingualName.fromJson(
                json['StationName'] as Map<String, dynamic>,
              ),
    );

Map<String, dynamic> _$TdxThsrStationDtoToJson(TdxThsrStationDto instance) =>
    <String, dynamic>{
      'StationID': instance.stationId,
      'StationName': instance.stationName,
    };

TdxThsrMultilingualName _$TdxThsrMultilingualNameFromJson(
  Map<String, dynamic> json,
) => TdxThsrMultilingualName(
  zhTw: json['Zh_tw'] as String? ?? '',
  en: json['En'] as String? ?? '',
);

Map<String, dynamic> _$TdxThsrMultilingualNameToJson(
  TdxThsrMultilingualName instance,
) => <String, dynamic>{'Zh_tw': instance.zhTw, 'En': instance.en};
