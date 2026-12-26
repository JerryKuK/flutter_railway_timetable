// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_memory.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferMemory {

 TransferDirection get direction; Station get departure; String? get transferTraStationId; String? get transferHsrStationId; Station get arrival;
/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferMemoryCopyWith<TransferMemory> get copyWith => _$TransferMemoryCopyWithImpl<TransferMemory>(this as TransferMemory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferMemory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferMemory&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.departure, _this.departure) || other.departure == _this.departure)&&(identical(other.transferTraStationId, _this.transferTraStationId) || other.transferTraStationId == _this.transferTraStationId)&&(identical(other.transferHsrStationId, _this.transferHsrStationId) || other.transferHsrStationId == _this.transferHsrStationId)&&(identical(other.arrival, _this.arrival) || other.arrival == _this.arrival));
}


@override
int get hashCode {
  final _this = this as TransferMemory;
  return Object.hash(runtimeType,_this.direction,_this.departure,_this.transferTraStationId,_this.transferHsrStationId,_this.arrival);
}

@override
String toString() {
  final _this = this as TransferMemory;
  return 'TransferMemory(direction: ${_this.direction}, departure: ${_this.departure}, transferTraStationId: ${_this.transferTraStationId}, transferHsrStationId: ${_this.transferHsrStationId}, arrival: ${_this.arrival})';
}


}

/// @nodoc
abstract mixin class $TransferMemoryCopyWith<$Res>  {
  factory $TransferMemoryCopyWith(TransferMemory value, $Res Function(TransferMemory) _then) = _$TransferMemoryCopyWithImpl;
@useResult
$Res call({
 TransferDirection direction, Station departure, String? transferTraStationId, String? transferHsrStationId, Station arrival
});


$StationCopyWith<$Res> get departure;$StationCopyWith<$Res> get arrival;

}
/// @nodoc
class _$TransferMemoryCopyWithImpl<$Res>
    implements $TransferMemoryCopyWith<$Res> {
  _$TransferMemoryCopyWithImpl(this._self, this._then);

  final TransferMemory _self;
  final $Res Function(TransferMemory) _then;

/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? direction = null,Object? departure = null,Object? transferTraStationId = freezed,Object? transferHsrStationId = freezed,Object? arrival = null,}) {
  return _then(TransferMemory(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,departure: null == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as Station,transferTraStationId: freezed == transferTraStationId ? _self.transferTraStationId : transferTraStationId // ignore: cast_nullable_to_non_nullable
as String?,transferHsrStationId: freezed == transferHsrStationId ? _self.transferHsrStationId : transferHsrStationId // ignore: cast_nullable_to_non_nullable
as String?,arrival: null == arrival ? _self.arrival : arrival // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}
/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get departure {
  
  return $StationCopyWith<$Res>(_self.departure, (value) {
    return _then(_self.copyWith(departure: value));
  });
}/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get arrival {
  
  return $StationCopyWith<$Res>(_self.arrival, (value) {
    return _then(_self.copyWith(arrival: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferMemory].
extension TransferMemoryPatterns on TransferMemory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferMemory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferMemory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferMemory value)  $default,){
final _that = this;
switch (_that) {
case _TransferMemory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferMemory value)?  $default,){
final _that = this;
switch (_that) {
case _TransferMemory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferDirection direction,  Station departure,  String? transferTraStationId,  String? transferHsrStationId,  Station arrival)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferMemory() when $default != null:
return $default(_that.direction,_that.departure,_that.transferTraStationId,_that.transferHsrStationId,_that.arrival);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferDirection direction,  Station departure,  String? transferTraStationId,  String? transferHsrStationId,  Station arrival)  $default,) {final _that = this;
switch (_that) {
case _TransferMemory():
return $default(_that.direction,_that.departure,_that.transferTraStationId,_that.transferHsrStationId,_that.arrival);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferDirection direction,  Station departure,  String? transferTraStationId,  String? transferHsrStationId,  Station arrival)?  $default,) {final _that = this;
switch (_that) {
case _TransferMemory() when $default != null:
return $default(_that.direction,_that.departure,_that.transferTraStationId,_that.transferHsrStationId,_that.arrival);case _:
  return null;

}
}

}

/// @nodoc


class _TransferMemory implements TransferMemory {
  const _TransferMemory({required this.direction, required this.departure, this.transferTraStationId, this.transferHsrStationId, required this.arrival});
  

@override final  TransferDirection direction;
@override final  Station departure;
@override final  String? transferTraStationId;
@override final  String? transferHsrStationId;
@override final  Station arrival;

/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferMemoryCopyWith<_TransferMemory> get copyWith => __$TransferMemoryCopyWithImpl<_TransferMemory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferMemory&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.departure, departure) || other.departure == departure)&&(identical(other.transferTraStationId, transferTraStationId) || other.transferTraStationId == transferTraStationId)&&(identical(other.transferHsrStationId, transferHsrStationId) || other.transferHsrStationId == transferHsrStationId)&&(identical(other.arrival, arrival) || other.arrival == arrival));
}


@override
int get hashCode {
    return Object.hash(runtimeType,direction,departure,transferTraStationId,transferHsrStationId,arrival);
}

@override
String toString() {
    return 'TransferMemory(direction: $direction, departure: $departure, transferTraStationId: $transferTraStationId, transferHsrStationId: $transferHsrStationId, arrival: $arrival)';
}


}

/// @nodoc
abstract mixin class _$TransferMemoryCopyWith<$Res> implements $TransferMemoryCopyWith<$Res> {
  factory _$TransferMemoryCopyWith(_TransferMemory value, $Res Function(_TransferMemory) _then) = __$TransferMemoryCopyWithImpl;
@override @useResult
$Res call({
 TransferDirection direction, Station departure, String? transferTraStationId, String? transferHsrStationId, Station arrival
});


@override $StationCopyWith<$Res> get departure;@override $StationCopyWith<$Res> get arrival;

}
/// @nodoc
class __$TransferMemoryCopyWithImpl<$Res>
    implements _$TransferMemoryCopyWith<$Res> {
  __$TransferMemoryCopyWithImpl(this._self, this._then);

  final _TransferMemory _self;
  final $Res Function(_TransferMemory) _then;

/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? direction = null,Object? departure = null,Object? transferTraStationId = freezed,Object? transferHsrStationId = freezed,Object? arrival = null,}) {
  return _then(_TransferMemory(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,departure: null == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as Station,transferTraStationId: freezed == transferTraStationId ? _self.transferTraStationId : transferTraStationId // ignore: cast_nullable_to_non_nullable
as String?,transferHsrStationId: freezed == transferHsrStationId ? _self.transferHsrStationId : transferHsrStationId // ignore: cast_nullable_to_non_nullable
as String?,arrival: null == arrival ? _self.arrival : arrival // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}

/// Create a copy of TransferMemory
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get departure {
  
  return $StationCopyWith<$Res>(_self.departure, (value) {
    return _then(_self.copyWith(departure: value));
  });
}/// Create a copy of TransferMemory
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
