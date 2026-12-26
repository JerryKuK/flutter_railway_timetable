// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferQuery {

 TransferDirection get direction; Station get departure; TransferStation get transferStation; Station get arrival;/// 營運日，`yyyy-MM-dd`。
 String get date;/// 第一段最早的出發時間，`HH:mm`。
 String get time;
/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferQueryCopyWith<TransferQuery> get copyWith => _$TransferQueryCopyWithImpl<TransferQuery>(this as TransferQuery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferQuery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferQuery&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.departure, _this.departure) || other.departure == _this.departure)&&(identical(other.transferStation, _this.transferStation) || other.transferStation == _this.transferStation)&&(identical(other.arrival, _this.arrival) || other.arrival == _this.arrival)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.time, _this.time) || other.time == _this.time));
}


@override
int get hashCode {
  final _this = this as TransferQuery;
  return Object.hash(runtimeType,_this.direction,_this.departure,_this.transferStation,_this.arrival,_this.date,_this.time);
}

@override
String toString() {
  final _this = this as TransferQuery;
  return 'TransferQuery(direction: ${_this.direction}, departure: ${_this.departure}, transferStation: ${_this.transferStation}, arrival: ${_this.arrival}, date: ${_this.date}, time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $TransferQueryCopyWith<$Res>  {
  factory $TransferQueryCopyWith(TransferQuery value, $Res Function(TransferQuery) _then) = _$TransferQueryCopyWithImpl;
@useResult
$Res call({
 TransferDirection direction, Station departure, TransferStation transferStation, Station arrival, String date, String time
});


$StationCopyWith<$Res> get departure;$TransferStationCopyWith<$Res> get transferStation;$StationCopyWith<$Res> get arrival;

}
/// @nodoc
class _$TransferQueryCopyWithImpl<$Res>
    implements $TransferQueryCopyWith<$Res> {
  _$TransferQueryCopyWithImpl(this._self, this._then);

  final TransferQuery _self;
  final $Res Function(TransferQuery) _then;

/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? direction = null,Object? departure = null,Object? transferStation = null,Object? arrival = null,Object? date = null,Object? time = null,}) {
  return _then(TransferQuery(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,departure: null == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as Station,transferStation: null == transferStation ? _self.transferStation : transferStation // ignore: cast_nullable_to_non_nullable
as TransferStation,arrival: null == arrival ? _self.arrival : arrival // ignore: cast_nullable_to_non_nullable
as Station,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get departure {
  
  return $StationCopyWith<$Res>(_self.departure, (value) {
    return _then(_self.copyWith(departure: value));
  });
}/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferStationCopyWith<$Res> get transferStation {
  
  return $TransferStationCopyWith<$Res>(_self.transferStation, (value) {
    return _then(_self.copyWith(transferStation: value));
  });
}/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get arrival {
  
  return $StationCopyWith<$Res>(_self.arrival, (value) {
    return _then(_self.copyWith(arrival: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferQuery].
extension TransferQueryPatterns on TransferQuery {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferQuery() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferQuery value)  $default,){
final _that = this;
switch (_that) {
case _TransferQuery():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferQuery value)?  $default,){
final _that = this;
switch (_that) {
case _TransferQuery() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferDirection direction,  Station departure,  TransferStation transferStation,  Station arrival,  String date,  String time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferQuery() when $default != null:
return $default(_that.direction,_that.departure,_that.transferStation,_that.arrival,_that.date,_that.time);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferDirection direction,  Station departure,  TransferStation transferStation,  Station arrival,  String date,  String time)  $default,) {final _that = this;
switch (_that) {
case _TransferQuery():
return $default(_that.direction,_that.departure,_that.transferStation,_that.arrival,_that.date,_that.time);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferDirection direction,  Station departure,  TransferStation transferStation,  Station arrival,  String date,  String time)?  $default,) {final _that = this;
switch (_that) {
case _TransferQuery() when $default != null:
return $default(_that.direction,_that.departure,_that.transferStation,_that.arrival,_that.date,_that.time);case _:
  return null;

}
}

}

/// @nodoc


class _TransferQuery implements TransferQuery {
  const _TransferQuery({required this.direction, required this.departure, required this.transferStation, required this.arrival, required this.date, required this.time});
  

@override final  TransferDirection direction;
@override final  Station departure;
@override final  TransferStation transferStation;
@override final  Station arrival;
/// 營運日，`yyyy-MM-dd`。
@override final  String date;
/// 第一段最早的出發時間，`HH:mm`。
@override final  String time;

/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferQueryCopyWith<_TransferQuery> get copyWith => __$TransferQueryCopyWithImpl<_TransferQuery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferQuery&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.departure, departure) || other.departure == departure)&&(identical(other.transferStation, transferStation) || other.transferStation == transferStation)&&(identical(other.arrival, arrival) || other.arrival == arrival)&&(identical(other.date, date) || other.date == date)&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode {
    return Object.hash(runtimeType,direction,departure,transferStation,arrival,date,time);
}

@override
String toString() {
    return 'TransferQuery(direction: $direction, departure: $departure, transferStation: $transferStation, arrival: $arrival, date: $date, time: $time)';
}


}

/// @nodoc
abstract mixin class _$TransferQueryCopyWith<$Res> implements $TransferQueryCopyWith<$Res> {
  factory _$TransferQueryCopyWith(_TransferQuery value, $Res Function(_TransferQuery) _then) = __$TransferQueryCopyWithImpl;
@override @useResult
$Res call({
 TransferDirection direction, Station departure, TransferStation transferStation, Station arrival, String date, String time
});


@override $StationCopyWith<$Res> get departure;@override $TransferStationCopyWith<$Res> get transferStation;@override $StationCopyWith<$Res> get arrival;

}
/// @nodoc
class __$TransferQueryCopyWithImpl<$Res>
    implements _$TransferQueryCopyWith<$Res> {
  __$TransferQueryCopyWithImpl(this._self, this._then);

  final _TransferQuery _self;
  final $Res Function(_TransferQuery) _then;

/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? direction = null,Object? departure = null,Object? transferStation = null,Object? arrival = null,Object? date = null,Object? time = null,}) {
  return _then(_TransferQuery(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,departure: null == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as Station,transferStation: null == transferStation ? _self.transferStation : transferStation // ignore: cast_nullable_to_non_nullable
as TransferStation,arrival: null == arrival ? _self.arrival : arrival // ignore: cast_nullable_to_non_nullable
as Station,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get departure {
  
  return $StationCopyWith<$Res>(_self.departure, (value) {
    return _then(_self.copyWith(departure: value));
  });
}/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferStationCopyWith<$Res> get transferStation {
  
  return $TransferStationCopyWith<$Res>(_self.transferStation, (value) {
    return _then(_self.copyWith(transferStation: value));
  });
}/// Create a copy of TransferQuery
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get arrival {
  
  return $StationCopyWith<$Res>(_self.arrival, (value) {
    return _then(_self.copyWith(arrival: value));
  });
}
}

// dart format on
