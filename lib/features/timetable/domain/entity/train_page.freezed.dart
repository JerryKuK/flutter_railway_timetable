// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'train_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TrainPage {

 List<Train> get trains; int get total;
/// Create a copy of TrainPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrainPageCopyWith<TrainPage> get copyWith => _$TrainPageCopyWithImpl<TrainPage>(this as TrainPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrainPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrainPage&&const DeepCollectionEquality().equals(other.trains, _this.trains)&&(identical(other.total, _this.total) || other.total == _this.total));
}


@override
int get hashCode {
  final _this = this as TrainPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.trains),_this.total);
}

@override
String toString() {
  final _this = this as TrainPage;
  return 'TrainPage(trains: ${_this.trains}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $TrainPageCopyWith<$Res>  {
  factory $TrainPageCopyWith(TrainPage value, $Res Function(TrainPage) _then) = _$TrainPageCopyWithImpl;
@useResult
$Res call({
 List<Train> trains, int total
});




}
/// @nodoc
class _$TrainPageCopyWithImpl<$Res>
    implements $TrainPageCopyWith<$Res> {
  _$TrainPageCopyWithImpl(this._self, this._then);

  final TrainPage _self;
  final $Res Function(TrainPage) _then;

/// Create a copy of TrainPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? trains = null,Object? total = null,}) {
  return _then(TrainPage(
trains: null == trains ? _self.trains : trains // ignore: cast_nullable_to_non_nullable
as List<Train>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TrainPage].
extension TrainPagePatterns on TrainPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrainPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrainPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrainPage value)  $default,){
final _that = this;
switch (_that) {
case _TrainPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrainPage value)?  $default,){
final _that = this;
switch (_that) {
case _TrainPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Train> trains,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrainPage() when $default != null:
return $default(_that.trains,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Train> trains,  int total)  $default,) {final _that = this;
switch (_that) {
case _TrainPage():
return $default(_that.trains,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Train> trains,  int total)?  $default,) {final _that = this;
switch (_that) {
case _TrainPage() when $default != null:
return $default(_that.trains,_that.total);case _:
  return null;

}
}

}

/// @nodoc


class _TrainPage implements TrainPage {
  const _TrainPage({required  List<Train> trains, required this.total}): _trains = trains;
  

 final  List<Train> _trains;
@override List<Train> get trains {
  if (_trains is EqualUnmodifiableListView) return _trains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trains);
}

@override final  int total;

/// Create a copy of TrainPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrainPageCopyWith<_TrainPage> get copyWith => __$TrainPageCopyWithImpl<_TrainPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrainPage&&const DeepCollectionEquality().equals(other.trains, _trains)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_trains),total);
}

@override
String toString() {
    return 'TrainPage(trains: $trains, total: $total)';
}


}

/// @nodoc
abstract mixin class _$TrainPageCopyWith<$Res> implements $TrainPageCopyWith<$Res> {
  factory _$TrainPageCopyWith(_TrainPage value, $Res Function(_TrainPage) _then) = __$TrainPageCopyWithImpl;
@override @useResult
$Res call({
 List<Train> trains, int total
});




}
/// @nodoc
class __$TrainPageCopyWithImpl<$Res>
    implements _$TrainPageCopyWith<$Res> {
  __$TrainPageCopyWithImpl(this._self, this._then);

  final _TrainPage _self;
  final $Res Function(_TrainPage) _then;

/// Create a copy of TrainPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? trains = null,Object? total = null,}) {
  return _then(_TrainPage(
trains: null == trains ? _self._trains : trains // ignore: cast_nullable_to_non_nullable
as List<Train>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
