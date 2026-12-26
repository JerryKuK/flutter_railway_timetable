// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_station.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferStation {

 Station get tra; Station get hsr;
/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferStationCopyWith<TransferStation> get copyWith => _$TransferStationCopyWithImpl<TransferStation>(this as TransferStation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferStation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferStation&&(identical(other.tra, _this.tra) || other.tra == _this.tra)&&(identical(other.hsr, _this.hsr) || other.hsr == _this.hsr));
}


@override
int get hashCode {
  final _this = this as TransferStation;
  return Object.hash(runtimeType,_this.tra,_this.hsr);
}

@override
String toString() {
  final _this = this as TransferStation;
  return 'TransferStation(tra: ${_this.tra}, hsr: ${_this.hsr})';
}


}

/// @nodoc
abstract mixin class $TransferStationCopyWith<$Res>  {
  factory $TransferStationCopyWith(TransferStation value, $Res Function(TransferStation) _then) = _$TransferStationCopyWithImpl;
@useResult
$Res call({
 Station tra, Station hsr
});


$StationCopyWith<$Res> get tra;$StationCopyWith<$Res> get hsr;

}
/// @nodoc
class _$TransferStationCopyWithImpl<$Res>
    implements $TransferStationCopyWith<$Res> {
  _$TransferStationCopyWithImpl(this._self, this._then);

  final TransferStation _self;
  final $Res Function(TransferStation) _then;

/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tra = null,Object? hsr = null,}) {
  return _then(TransferStation(
tra: null == tra ? _self.tra : tra // ignore: cast_nullable_to_non_nullable
as Station,hsr: null == hsr ? _self.hsr : hsr // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}
/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get tra {
  
  return $StationCopyWith<$Res>(_self.tra, (value) {
    return _then(_self.copyWith(tra: value));
  });
}/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get hsr {
  
  return $StationCopyWith<$Res>(_self.hsr, (value) {
    return _then(_self.copyWith(hsr: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferStation].
extension TransferStationPatterns on TransferStation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferStation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferStation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferStation value)  $default,){
final _that = this;
switch (_that) {
case _TransferStation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferStation value)?  $default,){
final _that = this;
switch (_that) {
case _TransferStation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Station tra,  Station hsr)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferStation() when $default != null:
return $default(_that.tra,_that.hsr);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Station tra,  Station hsr)  $default,) {final _that = this;
switch (_that) {
case _TransferStation():
return $default(_that.tra,_that.hsr);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Station tra,  Station hsr)?  $default,) {final _that = this;
switch (_that) {
case _TransferStation() when $default != null:
return $default(_that.tra,_that.hsr);case _:
  return null;

}
}

}

/// @nodoc


class _TransferStation extends TransferStation {
  const _TransferStation({required this.tra, required this.hsr}): super._();
  

@override final  Station tra;
@override final  Station hsr;

/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferStationCopyWith<_TransferStation> get copyWith => __$TransferStationCopyWithImpl<_TransferStation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferStation&&(identical(other.tra, tra) || other.tra == tra)&&(identical(other.hsr, hsr) || other.hsr == hsr));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tra,hsr);
}

@override
String toString() {
    return 'TransferStation(tra: $tra, hsr: $hsr)';
}


}

/// @nodoc
abstract mixin class _$TransferStationCopyWith<$Res> implements $TransferStationCopyWith<$Res> {
  factory _$TransferStationCopyWith(_TransferStation value, $Res Function(_TransferStation) _then) = __$TransferStationCopyWithImpl;
@override @useResult
$Res call({
 Station tra, Station hsr
});


@override $StationCopyWith<$Res> get tra;@override $StationCopyWith<$Res> get hsr;

}
/// @nodoc
class __$TransferStationCopyWithImpl<$Res>
    implements _$TransferStationCopyWith<$Res> {
  __$TransferStationCopyWithImpl(this._self, this._then);

  final _TransferStation _self;
  final $Res Function(_TransferStation) _then;

/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tra = null,Object? hsr = null,}) {
  return _then(_TransferStation(
tra: null == tra ? _self.tra : tra // ignore: cast_nullable_to_non_nullable
as Station,hsr: null == hsr ? _self.hsr : hsr // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}

/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get tra {
  
  return $StationCopyWith<$Res>(_self.tra, (value) {
    return _then(_self.copyWith(tra: value));
  });
}/// Create a copy of TransferStation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get hsr {
  
  return $StationCopyWith<$Res>(_self.hsr, (value) {
    return _then(_self.copyWith(hsr: value));
  });
}
}

// dart format on
