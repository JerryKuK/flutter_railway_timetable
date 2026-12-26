// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_selection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferSelection {

 TransferDirection get direction; Station get departure;/// 轉乘站清單取得之前是 null。
 TransferStation? get transferStation; Station get arrival;
/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferSelectionCopyWith<TransferSelection> get copyWith => _$TransferSelectionCopyWithImpl<TransferSelection>(this as TransferSelection, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferSelection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferSelection&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.departure, _this.departure) || other.departure == _this.departure)&&(identical(other.transferStation, _this.transferStation) || other.transferStation == _this.transferStation)&&(identical(other.arrival, _this.arrival) || other.arrival == _this.arrival));
}


@override
int get hashCode {
  final _this = this as TransferSelection;
  return Object.hash(runtimeType,_this.direction,_this.departure,_this.transferStation,_this.arrival);
}

@override
String toString() {
  final _this = this as TransferSelection;
  return 'TransferSelection(direction: ${_this.direction}, departure: ${_this.departure}, transferStation: ${_this.transferStation}, arrival: ${_this.arrival})';
}


}

/// @nodoc
abstract mixin class $TransferSelectionCopyWith<$Res>  {
  factory $TransferSelectionCopyWith(TransferSelection value, $Res Function(TransferSelection) _then) = _$TransferSelectionCopyWithImpl;
@useResult
$Res call({
 TransferDirection direction, Station departure, TransferStation? transferStation, Station arrival
});


$StationCopyWith<$Res> get departure;$TransferStationCopyWith<$Res>? get transferStation;$StationCopyWith<$Res> get arrival;

}
/// @nodoc
class _$TransferSelectionCopyWithImpl<$Res>
    implements $TransferSelectionCopyWith<$Res> {
  _$TransferSelectionCopyWithImpl(this._self, this._then);

  final TransferSelection _self;
  final $Res Function(TransferSelection) _then;

/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? direction = null,Object? departure = null,Object? transferStation = freezed,Object? arrival = null,}) {
  return _then(TransferSelection(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,departure: null == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as Station,transferStation: freezed == transferStation ? _self.transferStation : transferStation // ignore: cast_nullable_to_non_nullable
as TransferStation?,arrival: null == arrival ? _self.arrival : arrival // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}
/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get departure {
  
  return $StationCopyWith<$Res>(_self.departure, (value) {
    return _then(_self.copyWith(departure: value));
  });
}/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferStationCopyWith<$Res>? get transferStation {
    if (_self.transferStation == null) {
    return null;
  }

  return $TransferStationCopyWith<$Res>(_self.transferStation!, (value) {
    return _then(_self.copyWith(transferStation: value));
  });
}/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get arrival {
  
  return $StationCopyWith<$Res>(_self.arrival, (value) {
    return _then(_self.copyWith(arrival: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferSelection].
extension TransferSelectionPatterns on TransferSelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferSelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferSelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferSelection value)  $default,){
final _that = this;
switch (_that) {
case _TransferSelection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferSelection value)?  $default,){
final _that = this;
switch (_that) {
case _TransferSelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferDirection direction,  Station departure,  TransferStation? transferStation,  Station arrival)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferSelection() when $default != null:
return $default(_that.direction,_that.departure,_that.transferStation,_that.arrival);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferDirection direction,  Station departure,  TransferStation? transferStation,  Station arrival)  $default,) {final _that = this;
switch (_that) {
case _TransferSelection():
return $default(_that.direction,_that.departure,_that.transferStation,_that.arrival);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferDirection direction,  Station departure,  TransferStation? transferStation,  Station arrival)?  $default,) {final _that = this;
switch (_that) {
case _TransferSelection() when $default != null:
return $default(_that.direction,_that.departure,_that.transferStation,_that.arrival);case _:
  return null;

}
}

}

/// @nodoc


class _TransferSelection extends TransferSelection {
  const _TransferSelection({required this.direction, required this.departure, this.transferStation, required this.arrival}): super._();
  

@override final  TransferDirection direction;
@override final  Station departure;
/// 轉乘站清單取得之前是 null。
@override final  TransferStation? transferStation;
@override final  Station arrival;

/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferSelectionCopyWith<_TransferSelection> get copyWith => __$TransferSelectionCopyWithImpl<_TransferSelection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferSelection&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.departure, departure) || other.departure == departure)&&(identical(other.transferStation, transferStation) || other.transferStation == transferStation)&&(identical(other.arrival, arrival) || other.arrival == arrival));
}


@override
int get hashCode {
    return Object.hash(runtimeType,direction,departure,transferStation,arrival);
}

@override
String toString() {
    return 'TransferSelection(direction: $direction, departure: $departure, transferStation: $transferStation, arrival: $arrival)';
}


}

/// @nodoc
abstract mixin class _$TransferSelectionCopyWith<$Res> implements $TransferSelectionCopyWith<$Res> {
  factory _$TransferSelectionCopyWith(_TransferSelection value, $Res Function(_TransferSelection) _then) = __$TransferSelectionCopyWithImpl;
@override @useResult
$Res call({
 TransferDirection direction, Station departure, TransferStation? transferStation, Station arrival
});


@override $StationCopyWith<$Res> get departure;@override $TransferStationCopyWith<$Res>? get transferStation;@override $StationCopyWith<$Res> get arrival;

}
/// @nodoc
class __$TransferSelectionCopyWithImpl<$Res>
    implements _$TransferSelectionCopyWith<$Res> {
  __$TransferSelectionCopyWithImpl(this._self, this._then);

  final _TransferSelection _self;
  final $Res Function(_TransferSelection) _then;

/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? direction = null,Object? departure = null,Object? transferStation = freezed,Object? arrival = null,}) {
  return _then(_TransferSelection(
direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,departure: null == departure ? _self.departure : departure // ignore: cast_nullable_to_non_nullable
as Station,transferStation: freezed == transferStation ? _self.transferStation : transferStation // ignore: cast_nullable_to_non_nullable
as TransferStation?,arrival: null == arrival ? _self.arrival : arrival // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}

/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get departure {
  
  return $StationCopyWith<$Res>(_self.departure, (value) {
    return _then(_self.copyWith(departure: value));
  });
}/// Create a copy of TransferSelection
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferStationCopyWith<$Res>? get transferStation {
    if (_self.transferStation == null) {
    return null;
  }

  return $TransferStationCopyWith<$Res>(_self.transferStation!, (value) {
    return _then(_self.copyWith(transferStation: value));
  });
}/// Create a copy of TransferSelection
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
