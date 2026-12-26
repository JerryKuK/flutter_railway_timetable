// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_search_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferSearchState {

 TransferSelection get selection; List<TransferStation> get transferStations; TransferStationsStatus get transferStationsStatus;
/// Create a copy of TransferSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferSearchStateCopyWith<TransferSearchState> get copyWith => _$TransferSearchStateCopyWithImpl<TransferSearchState>(this as TransferSearchState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransferSearchState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferSearchState&&(identical(other.selection, _this.selection) || other.selection == _this.selection)&&const DeepCollectionEquality().equals(other.transferStations, _this.transferStations)&&(identical(other.transferStationsStatus, _this.transferStationsStatus) || other.transferStationsStatus == _this.transferStationsStatus));
}


@override
int get hashCode {
  final _this = this as TransferSearchState;
  return Object.hash(runtimeType,_this.selection,const DeepCollectionEquality().hash(_this.transferStations),_this.transferStationsStatus);
}

@override
String toString() {
  final _this = this as TransferSearchState;
  return 'TransferSearchState(selection: ${_this.selection}, transferStations: ${_this.transferStations}, transferStationsStatus: ${_this.transferStationsStatus})';
}


}

/// @nodoc
abstract mixin class $TransferSearchStateCopyWith<$Res>  {
  factory $TransferSearchStateCopyWith(TransferSearchState value, $Res Function(TransferSearchState) _then) = _$TransferSearchStateCopyWithImpl;
@useResult
$Res call({
 TransferSelection selection, List<TransferStation> transferStations, TransferStationsStatus transferStationsStatus
});


$TransferSelectionCopyWith<$Res> get selection;

}
/// @nodoc
class _$TransferSearchStateCopyWithImpl<$Res>
    implements $TransferSearchStateCopyWith<$Res> {
  _$TransferSearchStateCopyWithImpl(this._self, this._then);

  final TransferSearchState _self;
  final $Res Function(TransferSearchState) _then;

/// Create a copy of TransferSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selection = null,Object? transferStations = null,Object? transferStationsStatus = null,}) {
  return _then(TransferSearchState(
selection: null == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as TransferSelection,transferStations: null == transferStations ? _self.transferStations : transferStations // ignore: cast_nullable_to_non_nullable
as List<TransferStation>,transferStationsStatus: null == transferStationsStatus ? _self.transferStationsStatus : transferStationsStatus // ignore: cast_nullable_to_non_nullable
as TransferStationsStatus,
  ));
}
/// Create a copy of TransferSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferSelectionCopyWith<$Res> get selection {
  
  return $TransferSelectionCopyWith<$Res>(_self.selection, (value) {
    return _then(_self.copyWith(selection: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransferSearchState].
extension TransferSearchStatePatterns on TransferSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransferSearchState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransferSearchState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransferSearchState value)  $default,){
final _that = this;
switch (_that) {
case _TransferSearchState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransferSearchState value)?  $default,){
final _that = this;
switch (_that) {
case _TransferSearchState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransferSelection selection,  List<TransferStation> transferStations,  TransferStationsStatus transferStationsStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransferSearchState() when $default != null:
return $default(_that.selection,_that.transferStations,_that.transferStationsStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransferSelection selection,  List<TransferStation> transferStations,  TransferStationsStatus transferStationsStatus)  $default,) {final _that = this;
switch (_that) {
case _TransferSearchState():
return $default(_that.selection,_that.transferStations,_that.transferStationsStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransferSelection selection,  List<TransferStation> transferStations,  TransferStationsStatus transferStationsStatus)?  $default,) {final _that = this;
switch (_that) {
case _TransferSearchState() when $default != null:
return $default(_that.selection,_that.transferStations,_that.transferStationsStatus);case _:
  return null;

}
}

}

/// @nodoc


class _TransferSearchState implements TransferSearchState {
  const _TransferSearchState({required this.selection,  List<TransferStation> transferStations = const [], this.transferStationsStatus = TransferStationsStatus.loading}): _transferStations = transferStations;
  

@override final  TransferSelection selection;
 final  List<TransferStation> _transferStations;
@override@JsonKey() List<TransferStation> get transferStations {
  if (_transferStations is EqualUnmodifiableListView) return _transferStations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transferStations);
}

@override@JsonKey() final  TransferStationsStatus transferStationsStatus;

/// Create a copy of TransferSearchState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransferSearchStateCopyWith<_TransferSearchState> get copyWith => __$TransferSearchStateCopyWithImpl<_TransferSearchState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransferSearchState&&(identical(other.selection, selection) || other.selection == selection)&&const DeepCollectionEquality().equals(other.transferStations, _transferStations)&&(identical(other.transferStationsStatus, transferStationsStatus) || other.transferStationsStatus == transferStationsStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,selection,const DeepCollectionEquality().hash(_transferStations),transferStationsStatus);
}

@override
String toString() {
    return 'TransferSearchState(selection: $selection, transferStations: $transferStations, transferStationsStatus: $transferStationsStatus)';
}


}

/// @nodoc
abstract mixin class _$TransferSearchStateCopyWith<$Res> implements $TransferSearchStateCopyWith<$Res> {
  factory _$TransferSearchStateCopyWith(_TransferSearchState value, $Res Function(_TransferSearchState) _then) = __$TransferSearchStateCopyWithImpl;
@override @useResult
$Res call({
 TransferSelection selection, List<TransferStation> transferStations, TransferStationsStatus transferStationsStatus
});


@override $TransferSelectionCopyWith<$Res> get selection;

}
/// @nodoc
class __$TransferSearchStateCopyWithImpl<$Res>
    implements _$TransferSearchStateCopyWith<$Res> {
  __$TransferSearchStateCopyWithImpl(this._self, this._then);

  final _TransferSearchState _self;
  final $Res Function(_TransferSearchState) _then;

/// Create a copy of TransferSearchState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selection = null,Object? transferStations = null,Object? transferStationsStatus = null,}) {
  return _then(_TransferSearchState(
selection: null == selection ? _self.selection : selection // ignore: cast_nullable_to_non_nullable
as TransferSelection,transferStations: null == transferStations ? _self._transferStations : transferStations // ignore: cast_nullable_to_non_nullable
as List<TransferStation>,transferStationsStatus: null == transferStationsStatus ? _self.transferStationsStatus : transferStationsStatus // ignore: cast_nullable_to_non_nullable
as TransferStationsStatus,
  ));
}

/// Create a copy of TransferSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferSelectionCopyWith<$Res> get selection {
  
  return $TransferSelectionCopyWith<$Res>(_self.selection, (value) {
    return _then(_self.copyWith(selection: value));
  });
}
}

// dart format on
