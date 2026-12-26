// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_first_leg.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferFirstLeg {

 Train get train; List<TransferSecondLeg> get secondLegs;
/// Create a copy of TransferFirstLeg
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferFirstLegCopyWith<TransferFirstLeg> get copyWith => _$TransferFirstLegCopyWithImpl<TransferFirstLeg>(this as TransferFirstLeg, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferFirstLeg;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferFirstLeg&&(identical(other.train, _this.train) || other.train == _this.train)&&const DeepCollectionEquality().equals(other.secondLegs, _this.secondLegs));
}


@override
int get hashCode {
  final _this = this as TransferFirstLeg;
  return Object.hash(runtimeType,_this.train,const DeepCollectionEquality().hash(_this.secondLegs));
}

@override
String toString() {
  final _this = this as TransferFirstLeg;
  return 'TransferFirstLeg(train: ${_this.train}, secondLegs: ${_this.secondLegs})';
}


}

/// @nodoc
abstract mixin class $TransferFirstLegCopyWith<$Res>  {
  factory $TransferFirstLegCopyWith(TransferFirstLeg value, $Res Function(TransferFirstLeg) _then) = _$TransferFirstLegCopyWithImpl;
@useResult
$Res call({
 Train train, List<TransferSecondLeg> secondLegs
});


$TrainCopyWith<$Res> get train;

}
/// @nodoc
class _$TransferFirstLegCopyWithImpl<$Res>
    implements $TransferFirstLegCopyWith<$Res> {
  _$TransferFirstLegCopyWithImpl(this._self, this._then);

  final TransferFirstLeg _self;
  final $Res Function(TransferFirstLeg) _then;

/// Create a copy of TransferFirstLeg
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? train = null,Object? secondLegs = null,}) {
  return _then(TransferFirstLeg(
train: null == train ? _self.train : train // ignore: cast_nullable_to_non_nullable
as Train,secondLegs: null == secondLegs ? _self.secondLegs : secondLegs // ignore: cast_nullable_to_non_nullable
as List<TransferSecondLeg>,
  ));
}
/// Create a copy of TransferFirstLeg
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrainCopyWith<$Res> get train {
  
  return $TrainCopyWith<$Res>(_self.train, (value) {
    return _then(_self.copyWith(train: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferFirstLeg].
extension TransferFirstLegPatterns on TransferFirstLeg {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferFirstLeg value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferFirstLeg() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferFirstLeg value)  $default,){
final _that = this;
switch (_that) {
case _TransferFirstLeg():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferFirstLeg value)?  $default,){
final _that = this;
switch (_that) {
case _TransferFirstLeg() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Train train,  List<TransferSecondLeg> secondLegs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferFirstLeg() when $default != null:
return $default(_that.train,_that.secondLegs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Train train,  List<TransferSecondLeg> secondLegs)  $default,) {final _that = this;
switch (_that) {
case _TransferFirstLeg():
return $default(_that.train,_that.secondLegs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Train train,  List<TransferSecondLeg> secondLegs)?  $default,) {final _that = this;
switch (_that) {
case _TransferFirstLeg() when $default != null:
return $default(_that.train,_that.secondLegs);case _:
  return null;

}
}

}

/// @nodoc


class _TransferFirstLeg implements TransferFirstLeg {
  const _TransferFirstLeg({required this.train, required  List<TransferSecondLeg> secondLegs}): _secondLegs = secondLegs;
  

@override final  Train train;
 final  List<TransferSecondLeg> _secondLegs;
@override List<TransferSecondLeg> get secondLegs {
  if (_secondLegs is EqualUnmodifiableListView) return _secondLegs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_secondLegs);
}


/// Create a copy of TransferFirstLeg
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferFirstLegCopyWith<_TransferFirstLeg> get copyWith => __$TransferFirstLegCopyWithImpl<_TransferFirstLeg>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferFirstLeg&&(identical(other.train, train) || other.train == train)&&const DeepCollectionEquality().equals(other.secondLegs, _secondLegs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,train,const DeepCollectionEquality().hash(_secondLegs));
}

@override
String toString() {
    return 'TransferFirstLeg(train: $train, secondLegs: $secondLegs)';
}


}

/// @nodoc
abstract mixin class _$TransferFirstLegCopyWith<$Res> implements $TransferFirstLegCopyWith<$Res> {
  factory _$TransferFirstLegCopyWith(_TransferFirstLeg value, $Res Function(_TransferFirstLeg) _then) = __$TransferFirstLegCopyWithImpl;
@override @useResult
$Res call({
 Train train, List<TransferSecondLeg> secondLegs
});


@override $TrainCopyWith<$Res> get train;

}
/// @nodoc
class __$TransferFirstLegCopyWithImpl<$Res>
    implements _$TransferFirstLegCopyWith<$Res> {
  __$TransferFirstLegCopyWithImpl(this._self, this._then);

  final _TransferFirstLeg _self;
  final $Res Function(_TransferFirstLeg) _then;

/// Create a copy of TransferFirstLeg
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? train = null,Object? secondLegs = null,}) {
  return _then(_TransferFirstLeg(
train: null == train ? _self.train : train // ignore: cast_nullable_to_non_nullable
as Train,secondLegs: null == secondLegs ? _self._secondLegs : secondLegs // ignore: cast_nullable_to_non_nullable
as List<TransferSecondLeg>,
  ));
}

/// Create a copy of TransferFirstLeg
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrainCopyWith<$Res> get train {
  
  return $TrainCopyWith<$Res>(_self.train, (value) {
    return _then(_self.copyWith(train: value));
  });
}
}

/// @nodoc
mixin _$TransferSecondLeg {

 Train get train;/// 後端算好的轉乘分鐘數，App 不自己相減。
 int get transferMinutes;
/// Create a copy of TransferSecondLeg
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferSecondLegCopyWith<TransferSecondLeg> get copyWith => _$TransferSecondLegCopyWithImpl<TransferSecondLeg>(this as TransferSecondLeg, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferSecondLeg;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferSecondLeg&&(identical(other.train, _this.train) || other.train == _this.train)&&(identical(other.transferMinutes, _this.transferMinutes) || other.transferMinutes == _this.transferMinutes));
}


@override
int get hashCode {
  final _this = this as TransferSecondLeg;
  return Object.hash(runtimeType,_this.train,_this.transferMinutes);
}

@override
String toString() {
  final _this = this as TransferSecondLeg;
  return 'TransferSecondLeg(train: ${_this.train}, transferMinutes: ${_this.transferMinutes})';
}


}

/// @nodoc
abstract mixin class $TransferSecondLegCopyWith<$Res>  {
  factory $TransferSecondLegCopyWith(TransferSecondLeg value, $Res Function(TransferSecondLeg) _then) = _$TransferSecondLegCopyWithImpl;
@useResult
$Res call({
 Train train, int transferMinutes
});


$TrainCopyWith<$Res> get train;

}
/// @nodoc
class _$TransferSecondLegCopyWithImpl<$Res>
    implements $TransferSecondLegCopyWith<$Res> {
  _$TransferSecondLegCopyWithImpl(this._self, this._then);

  final TransferSecondLeg _self;
  final $Res Function(TransferSecondLeg) _then;

/// Create a copy of TransferSecondLeg
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? train = null,Object? transferMinutes = null,}) {
  return _then(TransferSecondLeg(
train: null == train ? _self.train : train // ignore: cast_nullable_to_non_nullable
as Train,transferMinutes: null == transferMinutes ? _self.transferMinutes : transferMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of TransferSecondLeg
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrainCopyWith<$Res> get train {
  
  return $TrainCopyWith<$Res>(_self.train, (value) {
    return _then(_self.copyWith(train: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferSecondLeg].
extension TransferSecondLegPatterns on TransferSecondLeg {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferSecondLeg value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferSecondLeg() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferSecondLeg value)  $default,){
final _that = this;
switch (_that) {
case _TransferSecondLeg():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferSecondLeg value)?  $default,){
final _that = this;
switch (_that) {
case _TransferSecondLeg() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Train train,  int transferMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferSecondLeg() when $default != null:
return $default(_that.train,_that.transferMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Train train,  int transferMinutes)  $default,) {final _that = this;
switch (_that) {
case _TransferSecondLeg():
return $default(_that.train,_that.transferMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Train train,  int transferMinutes)?  $default,) {final _that = this;
switch (_that) {
case _TransferSecondLeg() when $default != null:
return $default(_that.train,_that.transferMinutes);case _:
  return null;

}
}

}

/// @nodoc


class _TransferSecondLeg implements TransferSecondLeg {
  const _TransferSecondLeg({required this.train, required this.transferMinutes});
  

@override final  Train train;
/// 後端算好的轉乘分鐘數，App 不自己相減。
@override final  int transferMinutes;

/// Create a copy of TransferSecondLeg
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferSecondLegCopyWith<_TransferSecondLeg> get copyWith => __$TransferSecondLegCopyWithImpl<_TransferSecondLeg>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferSecondLeg&&(identical(other.train, train) || other.train == train)&&(identical(other.transferMinutes, transferMinutes) || other.transferMinutes == transferMinutes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,train,transferMinutes);
}

@override
String toString() {
    return 'TransferSecondLeg(train: $train, transferMinutes: $transferMinutes)';
}


}

/// @nodoc
abstract mixin class _$TransferSecondLegCopyWith<$Res> implements $TransferSecondLegCopyWith<$Res> {
  factory _$TransferSecondLegCopyWith(_TransferSecondLeg value, $Res Function(_TransferSecondLeg) _then) = __$TransferSecondLegCopyWithImpl;
@override @useResult
$Res call({
 Train train, int transferMinutes
});


@override $TrainCopyWith<$Res> get train;

}
/// @nodoc
class __$TransferSecondLegCopyWithImpl<$Res>
    implements _$TransferSecondLegCopyWith<$Res> {
  __$TransferSecondLegCopyWithImpl(this._self, this._then);

  final _TransferSecondLeg _self;
  final $Res Function(_TransferSecondLeg) _then;

/// Create a copy of TransferSecondLeg
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? train = null,Object? transferMinutes = null,}) {
  return _then(_TransferSecondLeg(
train: null == train ? _self.train : train // ignore: cast_nullable_to_non_nullable
as Train,transferMinutes: null == transferMinutes ? _self.transferMinutes : transferMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of TransferSecondLeg
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TrainCopyWith<$Res> get train {
  
  return $TrainCopyWith<$Res>(_self.train, (value) {
    return _then(_self.copyWith(train: value));
  });
}
}

// dart format on
