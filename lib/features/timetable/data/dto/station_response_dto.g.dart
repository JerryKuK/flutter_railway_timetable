// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TraStationsResponseDto _$TraStationsResponseDtoFromJson(
  Map<String, dynamic> json,
) => TraStationsResponseDto(
  stations:
      (json['stations'] as List<dynamic>)
          .map((e) => TraStationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$TraStationsResponseDtoToJson(
  TraStationsResponseDto instance,
) => <String, dynamic>{'stations': instance.stations};

TraStationDto _$TraStationDtoFromJson(Map<String, dynamic> json) =>
    TraStationDto(
      stationId: json['station_id'] as String,
      nameZh: json['name_zh'] as String,
      city: json['city'] as String,
    );

Map<String, dynamic> _$TraStationDtoToJson(TraStationDto instance) =>
    <String, dynamic>{
      'station_id': instance.stationId,
      'name_zh': instance.nameZh,
      'city': instance.city,
    };

ThsrStationsResponseDto _$ThsrStationsResponseDtoFromJson(
  Map<String, dynamic> json,
) => ThsrStationsResponseDto(
  stations:
      (json['stations'] as List<dynamic>)
          .map((e) => ThsrStationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$ThsrStationsResponseDtoToJson(
  ThsrStationsResponseDto instance,
) => <String, dynamic>{'stations': instance.stations};

ThsrStationDto _$ThsrStationDtoFromJson(Map<String, dynamic> json) =>
    ThsrStationDto(
      stationId: json['station_id'] as String,
      nameZh: json['name_zh'] as String,
      city: json['city'] as String? ?? '',
    );

Map<String, dynamic> _$ThsrStationDtoToJson(ThsrStationDto instance) =>
    <String, dynamic>{
      'station_id': instance.stationId,
      'name_zh': instance.nameZh,
      'city': instance.city,
    };
