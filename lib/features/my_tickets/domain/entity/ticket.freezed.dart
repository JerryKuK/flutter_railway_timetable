// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ticket.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Ticket {

 String get trainNo; String get trainTypeName; String get departureTime; String get arrivalTime; String get departureStation; String get arrivalStation; String get date; String get carriage; String get seat; TicketStatus get status;
/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketCopyWith<Ticket> get copyWith => _$TicketCopyWithImpl<Ticket>(this as Ticket, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Ticket;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ticket&&(identical(other.trainNo, _this.trainNo) || other.trainNo == _this.trainNo)&&(identical(other.trainTypeName, _this.trainTypeName) || other.trainTypeName == _this.trainTypeName)&&(identical(other.departureTime, _this.departureTime) || other.departureTime == _this.departureTime)&&(identical(other.arrivalTime, _this.arrivalTime) || other.arrivalTime == _this.arrivalTime)&&(identical(other.departureStation, _this.departureStation) || other.departureStation == _this.departureStation)&&(identical(other.arrivalStation, _this.arrivalStation) || other.arrivalStation == _this.arrivalStation)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.carriage, _this.carriage) || other.carriage == _this.carriage)&&(identical(other.seat, _this.seat) || other.seat == _this.seat)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as Ticket;
  return Object.hash(runtimeType,_this.trainNo,_this.trainTypeName,_this.departureTime,_this.arrivalTime,_this.departureStation,_this.arrivalStation,_this.date,_this.carriage,_this.seat,_this.status);
}

@override
String toString() {
  final _this = this as Ticket;
  return 'Ticket(trainNo: ${_this.trainNo}, trainTypeName: ${_this.trainTypeName}, departureTime: ${_this.departureTime}, arrivalTime: ${_this.arrivalTime}, departureStation: ${_this.departureStation}, arrivalStation: ${_this.arrivalStation}, date: ${_this.date}, carriage: ${_this.carriage}, seat: ${_this.seat}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $TicketCopyWith<$Res>  {
  factory $TicketCopyWith(Ticket value, $Res Function(Ticket) _then) = _$TicketCopyWithImpl;
@useResult
$Res call({
 String trainNo, String trainTypeName, String departureTime, String arrivalTime, String departureStation, String arrivalStation, String date, String carriage, String seat, TicketStatus status
});




}
/// @nodoc
class _$TicketCopyWithImpl<$Res>
    implements $TicketCopyWith<$Res> {
  _$TicketCopyWithImpl(this._self, this._then);

  final Ticket _self;
  final $Res Function(Ticket) _then;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trainNo = null,Object? trainTypeName = null,Object? departureTime = null,Object? arrivalTime = null,Object? departureStation = null,Object? arrivalStation = null,Object? date = null,Object? carriage = null,Object? seat = null,Object? status = null,}) {
  return _then(Ticket(
trainNo: null == trainNo ? _self.trainNo : trainNo // ignore: cast_nullable_to_non_nullable
as String,trainTypeName: null == trainTypeName ? _self.trainTypeName : trainTypeName // ignore: cast_nullable_to_non_nullable
as String,departureTime: null == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String,arrivalTime: null == arrivalTime ? _self.arrivalTime : arrivalTime // ignore: cast_nullable_to_non_nullable
as String,departureStation: null == departureStation ? _self.departureStation : departureStation // ignore: cast_nullable_to_non_nullable
as String,arrivalStation: null == arrivalStation ? _self.arrivalStation : arrivalStation // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,carriage: null == carriage ? _self.carriage : carriage // ignore: cast_nullable_to_non_nullable
as String,seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [Ticket].
extension TicketPatterns on Ticket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ticket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ticket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ticket value)  $default,){
final _that = this;
switch (_that) {
case _Ticket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ticket value)?  $default,){
final _that = this;
switch (_that) {
case _Ticket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String trainNo,  String trainTypeName,  String departureTime,  String arrivalTime,  String departureStation,  String arrivalStation,  String date,  String carriage,  String seat,  TicketStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ticket() when $default != null:
return $default(_that.trainNo,_that.trainTypeName,_that.departureTime,_that.arrivalTime,_that.departureStation,_that.arrivalStation,_that.date,_that.carriage,_that.seat,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String trainNo,  String trainTypeName,  String departureTime,  String arrivalTime,  String departureStation,  String arrivalStation,  String date,  String carriage,  String seat,  TicketStatus status)  $default,) {final _that = this;
switch (_that) {
case _Ticket():
return $default(_that.trainNo,_that.trainTypeName,_that.departureTime,_that.arrivalTime,_that.departureStation,_that.arrivalStation,_that.date,_that.carriage,_that.seat,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String trainNo,  String trainTypeName,  String departureTime,  String arrivalTime,  String departureStation,  String arrivalStation,  String date,  String carriage,  String seat,  TicketStatus status)?  $default,) {final _that = this;
switch (_that) {
case _Ticket() when $default != null:
return $default(_that.trainNo,_that.trainTypeName,_that.departureTime,_that.arrivalTime,_that.departureStation,_that.arrivalStation,_that.date,_that.carriage,_that.seat,_that.status);case _:
  return null;

}
}

}

/// @nodoc


class _Ticket implements Ticket {
  const _Ticket({required this.trainNo, required this.trainTypeName, required this.departureTime, required this.arrivalTime, required this.departureStation, required this.arrivalStation, required this.date, required this.carriage, required this.seat, required this.status});
  

@override final  String trainNo;
@override final  String trainTypeName;
@override final  String departureTime;
@override final  String arrivalTime;
@override final  String departureStation;
@override final  String arrivalStation;
@override final  String date;
@override final  String carriage;
@override final  String seat;
@override final  TicketStatus status;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketCopyWith<_Ticket> get copyWith => __$TicketCopyWithImpl<_Ticket>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ticket&&(identical(other.trainNo, trainNo) || other.trainNo == trainNo)&&(identical(other.trainTypeName, trainTypeName) || other.trainTypeName == trainTypeName)&&(identical(other.departureTime, departureTime) || other.departureTime == departureTime)&&(identical(other.arrivalTime, arrivalTime) || other.arrivalTime == arrivalTime)&&(identical(other.departureStation, departureStation) || other.departureStation == departureStation)&&(identical(other.arrivalStation, arrivalStation) || other.arrivalStation == arrivalStation)&&(identical(other.date, date) || other.date == date)&&(identical(other.carriage, carriage) || other.carriage == carriage)&&(identical(other.seat, seat) || other.seat == seat)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,trainNo,trainTypeName,departureTime,arrivalTime,departureStation,arrivalStation,date,carriage,seat,status);
}

@override
String toString() {
    return 'Ticket(trainNo: $trainNo, trainTypeName: $trainTypeName, departureTime: $departureTime, arrivalTime: $arrivalTime, departureStation: $departureStation, arrivalStation: $arrivalStation, date: $date, carriage: $carriage, seat: $seat, status: $status)';
}


}

/// @nodoc
abstract mixin class _$TicketCopyWith<$Res> implements $TicketCopyWith<$Res> {
  factory _$TicketCopyWith(_Ticket value, $Res Function(_Ticket) _then) = __$TicketCopyWithImpl;
@override @useResult
$Res call({
 String trainNo, String trainTypeName, String departureTime, String arrivalTime, String departureStation, String arrivalStation, String date, String carriage, String seat, TicketStatus status
});




}
/// @nodoc
class __$TicketCopyWithImpl<$Res>
    implements _$TicketCopyWith<$Res> {
  __$TicketCopyWithImpl(this._self, this._then);

  final _Ticket _self;
  final $Res Function(_Ticket) _then;

/// Create a copy of Ticket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trainNo = null,Object? trainTypeName = null,Object? departureTime = null,Object? arrivalTime = null,Object? departureStation = null,Object? arrivalStation = null,Object? date = null,Object? carriage = null,Object? seat = null,Object? status = null,}) {
  return _then(_Ticket(
trainNo: null == trainNo ? _self.trainNo : trainNo // ignore: cast_nullable_to_non_nullable
as String,trainTypeName: null == trainTypeName ? _self.trainTypeName : trainTypeName // ignore: cast_nullable_to_non_nullable
as String,departureTime: null == departureTime ? _self.departureTime : departureTime // ignore: cast_nullable_to_non_nullable
as String,arrivalTime: null == arrivalTime ? _self.arrivalTime : arrivalTime // ignore: cast_nullable_to_non_nullable
as String,departureStation: null == departureStation ? _self.departureStation : departureStation // ignore: cast_nullable_to_non_nullable
as String,arrivalStation: null == arrivalStation ? _self.arrivalStation : arrivalStation // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,carriage: null == carriage ? _self.carriage : carriage // ignore: cast_nullable_to_non_nullable
as String,seat: null == seat ? _self.seat : seat // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,
  ));
}


}

// dart format on
