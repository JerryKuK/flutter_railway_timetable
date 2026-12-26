// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_result_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferResultState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultState()';
}


}

/// @nodoc
class $TransferResultStateCopyWith<$Res>  {
$TransferResultStateCopyWith(TransferResultState _, $Res Function(TransferResultState) __);
}


/// Adds pattern-matching-related methods to [TransferResultState].
extension TransferResultStatePatterns on TransferResultState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TransferResultInitial value)?  initial,TResult Function( TransferResultLoading value)?  loading,TResult Function( TransferResultLoaded value)?  loaded,TResult Function( TransferResultEmpty value)?  empty,TResult Function( TransferResultUnavailable value)?  unavailable,TResult Function( TransferResultError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TransferResultInitial() when initial != null:
return initial(_that);case TransferResultLoading() when loading != null:
return loading(_that);case TransferResultLoaded() when loaded != null:
return loaded(_that);case TransferResultEmpty() when empty != null:
return empty(_that);case TransferResultUnavailable() when unavailable != null:
return unavailable(_that);case TransferResultError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TransferResultInitial value)  initial,required TResult Function( TransferResultLoading value)  loading,required TResult Function( TransferResultLoaded value)  loaded,required TResult Function( TransferResultEmpty value)  empty,required TResult Function( TransferResultUnavailable value)  unavailable,required TResult Function( TransferResultError value)  error,}){
final _that = this;
switch (_that) {
case TransferResultInitial():
return initial(_that);case TransferResultLoading():
return loading(_that);case TransferResultLoaded():
return loaded(_that);case TransferResultEmpty():
return empty(_that);case TransferResultUnavailable():
return unavailable(_that);case TransferResultError():
return error(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TransferResultInitial value)?  initial,TResult? Function( TransferResultLoading value)?  loading,TResult? Function( TransferResultLoaded value)?  loaded,TResult? Function( TransferResultEmpty value)?  empty,TResult? Function( TransferResultUnavailable value)?  unavailable,TResult? Function( TransferResultError value)?  error,}){
final _that = this;
switch (_that) {
case TransferResultInitial() when initial != null:
return initial(_that);case TransferResultLoading() when loading != null:
return loading(_that);case TransferResultLoaded() when loaded != null:
return loaded(_that);case TransferResultEmpty() when empty != null:
return empty(_that);case TransferResultUnavailable() when unavailable != null:
return unavailable(_that);case TransferResultError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( PagingState<int, TransferFirstLeg> paging,  int? expandedIndex)?  loaded,TResult Function()?  empty,TResult Function()?  unavailable,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TransferResultInitial() when initial != null:
return initial();case TransferResultLoading() when loading != null:
return loading();case TransferResultLoaded() when loaded != null:
return loaded(_that.paging,_that.expandedIndex);case TransferResultEmpty() when empty != null:
return empty();case TransferResultUnavailable() when unavailable != null:
return unavailable();case TransferResultError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( PagingState<int, TransferFirstLeg> paging,  int? expandedIndex)  loaded,required TResult Function()  empty,required TResult Function()  unavailable,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case TransferResultInitial():
return initial();case TransferResultLoading():
return loading();case TransferResultLoaded():
return loaded(_that.paging,_that.expandedIndex);case TransferResultEmpty():
return empty();case TransferResultUnavailable():
return unavailable();case TransferResultError():
return error(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( PagingState<int, TransferFirstLeg> paging,  int? expandedIndex)?  loaded,TResult? Function()?  empty,TResult? Function()?  unavailable,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case TransferResultInitial() when initial != null:
return initial();case TransferResultLoading() when loading != null:
return loading();case TransferResultLoaded() when loaded != null:
return loaded(_that.paging,_that.expandedIndex);case TransferResultEmpty() when empty != null:
return empty();case TransferResultUnavailable() when unavailable != null:
return unavailable();case TransferResultError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class TransferResultInitial implements TransferResultState {
  const TransferResultInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultState.initial()';
}


}




/// @nodoc


class TransferResultLoading implements TransferResultState {
  const TransferResultLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultState.loading()';
}


}




/// @nodoc


class TransferResultLoaded implements TransferResultState {
  const TransferResultLoaded(this.paging, {this.expandedIndex});
  

 final  PagingState<int, TransferFirstLeg> paging;
 final  int? expandedIndex;

/// Create a copy of TransferResultState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferResultLoadedCopyWith<TransferResultLoaded> get copyWith => _$TransferResultLoadedCopyWithImpl<TransferResultLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultLoaded&&(identical(other.paging, paging) || other.paging == paging)&&(identical(other.expandedIndex, expandedIndex) || other.expandedIndex == expandedIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,paging,expandedIndex);
}

@override
String toString() {
    return 'TransferResultState.loaded(paging: $paging, expandedIndex: $expandedIndex)';
}


}

/// @nodoc
abstract mixin class $TransferResultLoadedCopyWith<$Res> implements $TransferResultStateCopyWith<$Res> {
  factory $TransferResultLoadedCopyWith(TransferResultLoaded value, $Res Function(TransferResultLoaded) _then) = _$TransferResultLoadedCopyWithImpl;
@useResult
$Res call({
 PagingState<int, TransferFirstLeg> paging, int? expandedIndex
});




}
/// @nodoc
class _$TransferResultLoadedCopyWithImpl<$Res>
    implements $TransferResultLoadedCopyWith<$Res> {
  _$TransferResultLoadedCopyWithImpl(this._self, this._then);

  final TransferResultLoaded _self;
  final $Res Function(TransferResultLoaded) _then;

/// Create a copy of TransferResultState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? paging = null,Object? expandedIndex = freezed,}) {
  return _then(TransferResultLoaded(
null == paging ? _self.paging : paging // ignore: cast_nullable_to_non_nullable
as PagingState<int, TransferFirstLeg>,expandedIndex: freezed == expandedIndex ? _self.expandedIndex : expandedIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class TransferResultEmpty implements TransferResultState {
  const TransferResultEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultState.empty()';
}


}




/// @nodoc


class TransferResultUnavailable implements TransferResultState {
  const TransferResultUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultState.unavailable()';
}


}




/// @nodoc


class TransferResultError implements TransferResultState {
  const TransferResultError(this.message);
  

 final  String message;

/// Create a copy of TransferResultState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferResultErrorCopyWith<TransferResultError> get copyWith => _$TransferResultErrorCopyWithImpl<TransferResultError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'TransferResultState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $TransferResultErrorCopyWith<$Res> implements $TransferResultStateCopyWith<$Res> {
  factory $TransferResultErrorCopyWith(TransferResultError value, $Res Function(TransferResultError) _then) = _$TransferResultErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$TransferResultErrorCopyWithImpl<$Res>
    implements $TransferResultErrorCopyWith<$Res> {
  _$TransferResultErrorCopyWithImpl(this._self, this._then);

  final TransferResultError _self;
  final $Res Function(TransferResultError) _then;

/// Create a copy of TransferResultState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(TransferResultError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
