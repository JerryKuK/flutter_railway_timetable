// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timetable_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TraTimetableResponseDto _$TraTimetableResponseDtoFromJson(
  Map<String, dynamic> json,
) => TraTimetableResponseDto(
  total: (json['total'] as num).toInt(),
  trains:
      (json['trains'] as List<dynamic>)
          .map((e) => TraTrainDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$TraTimetableResponseDtoToJson(
  TraTimetableResponseDto instance,
) => <String, dynamic>{'total': instance.total, 'trains': instance.trains};

TraTrainDto _$TraTrainDtoFromJson(Map<String, dynamic> json) => TraTrainDto(
  trainNo: json['train_no'] as String,
  trainTypeNameZh: json['train_type_name_zh'] as String,
  departureTime: DateTime.parse(json['departure_time'] as String),
  arrivalTime: DateTime.parse(json['arrival_time'] as String),
  fares:
      json['fares'] == null
          ? null
          : TraFaresDto.fromJson(json['fares'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TraTrainDtoToJson(TraTrainDto instance) =>
    <String, dynamic>{
      'train_no': instance.trainNo,
      'train_type_name_zh': instance.trainTypeNameZh,
      'departure_time': instance.departureTime.toIso8601String(),
      'arrival_time': instance.arrivalTime.toIso8601String(),
      'fares': instance.fares,
    };

TraFaresDto _$TraFaresDtoFromJson(Map<String, dynamic> json) =>
    TraFaresDto(adult: (json['adult'] as num).toInt());

Map<String, dynamic> _$TraFaresDtoToJson(TraFaresDto instance) =>
    <String, dynamic>{'adult': instance.adult};

ThsrTimetableResponseDto _$ThsrTimetableResponseDtoFromJson(
  Map<String, dynamic> json,
) => ThsrTimetableResponseDto(
  total: (json['total'] as num).toInt(),
  trains:
      (json['trains'] as List<dynamic>)
          .map((e) => ThsrTrainDto.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$ThsrTimetableResponseDtoToJson(
  ThsrTimetableResponseDto instance,
) => <String, dynamic>{'total': instance.total, 'trains': instance.trains};

ThsrTrainDto _$ThsrTrainDtoFromJson(Map<String, dynamic> json) => ThsrTrainDto(
  trainNo: json['train_no'] as String,
  departureTime: DateTime.parse(json['departure_time'] as String),
  arrivalTime: DateTime.parse(json['arrival_time'] as String),
  fares:
      json['fares'] == null
          ? null
          : ThsrFaresDto.fromJson(json['fares'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ThsrTrainDtoToJson(ThsrTrainDto instance) =>
    <String, dynamic>{
      'train_no': instance.trainNo,
      'departure_time': instance.departureTime.toIso8601String(),
      'arrival_time': instance.arrivalTime.toIso8601String(),
      'fares': instance.fares,
    };

ThsrFaresDto _$ThsrFaresDtoFromJson(Map<String, dynamic> json) =>
    ThsrFaresDto(unreserved: (json['unreserved'] as num?)?.toInt());

Map<String, dynamic> _$ThsrFaresDtoToJson(ThsrFaresDto instance) =>
    <String, dynamic>{'unreserved': instance.unreserved};
