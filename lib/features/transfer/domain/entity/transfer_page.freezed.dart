// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferPage {

 List<TransferFirstLeg> get firstLegs; int get total;
/// Create a copy of TransferPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferPageCopyWith<TransferPage> get copyWith => _$TransferPageCopyWithImpl<TransferPage>(this as TransferPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferPage&&const DeepCollectionEquality().equals(other.firstLegs, _this.firstLegs)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as TransferPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.firstLegs),_this.total);
}

@override
String toString() {
  final _this = this as TransferPage;
  return 'TransferPage(firstLegs: ${_this.firstLegs}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $TransferPageCopyWith<$Res>  {
  factory $TransferPageCopyWith(TransferPage value, $Res Function(TransferPage) _then) = _$TransferPageCopyWithImpl;
@useResult
$Res call({
 List<TransferFirstLeg> firstLegs, int total
});




}
/// @nodoc
class _$TransferPageCopyWithImpl<$Res>
    implements $TransferPageCopyWith<$Res> {
  _$TransferPageCopyWithImpl(this._self, this._then);

  final TransferPage _self;
  final $Res Function(TransferPage) _then;

/// Create a copy of TransferPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstLegs = null,Object? total = null,}) {
  return _then(TransferPage(
firstLegs: null == firstLegs ? _self.firstLegs : firstLegs // ignore: cast_nullable_to_non_nullable
as List<TransferFirstLeg>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TransferPage].
extension TransferPagePatterns on TransferPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferPage value)  $default,){
final _that = this;
switch (_that) {
case _TransferPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferPage value)?  $default,){
final _that = this;
switch (_that) {
case _TransferPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TransferFirstLeg> firstLegs,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferPage() when $default != null:
return $default(_that.firstLegs,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TransferFirstLeg> firstLegs,  int total)  $default,) {final _that = this;
switch (_that) {
case _TransferPage():
return $default(_that.firstLegs,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TransferFirstLeg> firstLegs,  int total)?  $default,) {final _that = this;
switch (_that) {
case _TransferPage() when $default != null:
return $default(_that.firstLegs,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _TransferPage implements TransferPage {
  const _TransferPage({required  List<TransferFirstLeg> firstLegs, required this.total}): _firstLegs = firstLegs;
  

 final  List<TransferFirstLeg> _firstLegs;
@override List<TransferFirstLeg> get firstLegs {
  if (_firstLegs is EqualUnmodifiableListView) return _firstLegs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_firstLegs);
}

@override final  int total;

/// Create a copy of TransferPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferPageCopyWith<_TransferPage> get copyWith => __$TransferPageCopyWithImpl<_TransferPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferPage&&const DeepCollectionEquality().equals(other.firstLegs, _firstLegs)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_firstLegs),total);
}

@override
String toString() {
    return 'TransferPage(firstLegs: $firstLegs, total: $total)';
}


}

/// @nodoc
abstract mixin class _$TransferPageCopyWith<$Res> implements $TransferPageCopyWith<$Res> {
  factory _$TransferPageCopyWith(_TransferPage value, $Res Function(_TransferPage) _then) = __$TransferPageCopyWithImpl;
@override @useResult
$Res call({
 List<TransferFirstLeg> firstLegs, int total
});




}
/// @nodoc
class __$TransferPageCopyWithImpl<$Res>
    implements _$TransferPageCopyWith<$Res> {
  __$TransferPageCopyWithImpl(this._self, this._then);

  final _TransferPage _self;
  final $Res Function(_TransferPage) _then;

/// Create a copy of TransferPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstLegs = null,Object? total = null,}) {
  return _then(_TransferPage(
firstLegs: null == firstLegs ? _self._firstLegs : firstLegs // ignore: cast_nullable_to_non_nullable
as List<TransferFirstLeg>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
