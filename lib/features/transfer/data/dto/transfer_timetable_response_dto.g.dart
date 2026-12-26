// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_timetable_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TraToThsrTimetableResponseDto _$TraToThsrTimetableResponseDtoFromJson(
  Map<String, dynamic> json,
) => TraToThsrTimetableResponseDto(
  total: (json['total'] as num).toInt(),
  trains:
      (json['trains'] as List<dynamic>)
          .map((e) => TraFirstLegDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$TraToThsrTimetableResponseDtoToJson(
  TraToThsrTimetableResponseDto instance,
) => <String, dynamic>{'total': instance.total, 'trains': instance.trains};

TraFirstLegDto _$TraFirstLegDtoFromJson(Map<String, dynamic> json) =>
    TraFirstLegDto(
      trainNo: json['train_no'] as String,
      trainTypeNameZh: json['train_type_name_zh'] as String,
      departureTime: DateTime.parse(json['departure_time'] as String),
      arrivalTime: DateTime.parse(json['arrival_time'] as String),
      fares:
          json['fares'] == null
              ? null
              : TraFaresDto.fromJson(json['fares'] as Map<String, dynamic>),
      secondLegs:
          (json['second_legs'] as List<dynamic>)
              .map((e) => ThsrSecondLegDto.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$TraFirstLegDtoToJson(TraFirstLegDto instance) =>
    <String, dynamic>{
      'train_no': instance.trainNo,
      'train_type_name_zh': instance.trainTypeNameZh,
      'departure_time': instance.departureTime.toIso8601String(),
      'arrival_time': instance.arrivalTime.toIso8601String(),
      'fares': instance.fares,
      'second_legs': instance.secondLegs,
    };

ThsrSecondLegDto _$ThsrSecondLegDtoFromJson(Map<String, dynamic> json) =>
    ThsrSecondLegDto(
      trainNo: json['train_no'] as String,
      departureTime: DateTime.parse(json['departure_time'] as String),
      arrivalTime: DateTime.parse(json['arrival_time'] as String),
      fares:
          json['fares'] == null
              ? null
              : ThsrFaresDto.fromJson(json['fares'] as Map<String, dynamic>),
      transferMinutes: (json['transfer_minutes'] as num).toInt(),
    );

Map<String, dynamic> _$ThsrSecondLegDtoToJson(ThsrSecondLegDto instance) =>
    <String, dynamic>{
      'train_no': instance.trainNo,
      'departure_time': instance.departureTime.toIso8601String(),
      'arrival_time': instance.arrivalTime.toIso8601String(),
      'fares': instance.fares,
      'transfer_minutes': instance.transferMinutes,
    };

ThsrToTraTimetableResponseDto _$ThsrToTraTimetableResponseDtoFromJson(
  Map<String, dynamic> json,
) => ThsrToTraTimetableResponseDto(
  total: (json['total'] as num).toInt(),
  trains:
      (json['trains'] as List<dynamic>)
          .map((e) => ThsrFirstLegDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$ThsrToTraTimetableResponseDtoToJson(
  ThsrToTraTimetableResponseDto instance,
) => <String, dynamic>{'total': instance.total, 'trains': instance.trains};

ThsrFirstLegDto _$ThsrFirstLegDtoFromJson(Map<String, dynamic> json) =>
    ThsrFirstLegDto(
      trainNo: json['train_no'] as String,
      departureTime: DateTime.parse(json['departure_time'] as String),
      arrivalTime: DateTime.parse(json['arrival_time'] as String),
      fares:
          json['fares'] == null
              ? null
              : ThsrFaresDto.fromJson(json['fares'] as Map<String, dynamic>),
      secondLegs:
          (json['second_legs'] as List<dynamic>)
              .map((e) => TraSecondLegDto.fromJson(e as Map<String, dynamic>))
              .toList(),
    );

Map<String, dynamic> _$ThsrFirstLegDtoToJson(ThsrFirstLegDto instance) =>
    <String, dynamic>{
      'train_no': instance.trainNo,
      'departure_time': instance.departureTime.toIso8601String(),
      'arrival_time': instance.arrivalTime.toIso8601String(),
      'fares': instance.fares,
      'second_legs': instance.secondLegs,
    };

TraSecondLegDto _$TraSecondLegDtoFromJson(Map<String, dynamic> json) =>
    TraSecondLegDto(
      trainNo: json['train_no'] as String,
      trainTypeNameZh: json['train_type_name_zh'] as String,
      departureTime: DateTime.parse(json['departure_time'] as String),
      arrivalTime: DateTime.parse(json['arrival_time'] as String),
      fares:
          json['fares'] == null
              ? null
              : TraFaresDto.fromJson(json['fares'] as Map<String, dynamic>),
      transferMinutes: (json['transfer_minutes'] as num).toInt(),
    );

Map<String, dynamic> _$TraSecondLegDtoToJson(TraSecondLegDto instance) =>
    <String, dynamic>{
      'train_no': instance.trainNo,
      'train_type_name_zh': instance.trainTypeNameZh,
      'departure_time': instance.departureTime.toIso8601String(),
      'arrival_time': instance.arrivalTime.toIso8601String(),
      'fares': instance.fares,
      'transfer_minutes': instance.transferMinutes,
    };
