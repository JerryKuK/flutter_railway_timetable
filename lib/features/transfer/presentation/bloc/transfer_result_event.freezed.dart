// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_result_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferResultEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferResultEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultEvent()';
}


}

/// @nodoc
class $TransferResultEventCopyWith<$Res>  {
$TransferResultEventCopyWith(TransferResultEvent _, $Res Function(TransferResultEvent) __);
}


/// Adds pattern-matching-related methods to [TransferResultEvent].
extension TransferResultEventPatterns on TransferResultEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadTransferResult value)?  load,TResult Function( LoadNextTransferPage value)?  loadNextPage,TResult Function( RetryTransferResult value)?  retry,TResult Function( ToggleFirstLeg value)?  toggleFirstLeg,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadTransferResult() when load != null:
return load(_that);case LoadNextTransferPage() when loadNextPage != null:
return loadNextPage(_that);case RetryTransferResult() when retry != null:
return retry(_that);case ToggleFirstLeg() when toggleFirstLeg != null:
return toggleFirstLeg(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadTransferResult value)  load,required TResult Function( LoadNextTransferPage value)  loadNextPage,required TResult Function( RetryTransferResult value)  retry,required TResult Function( ToggleFirstLeg value)  toggleFirstLeg,}){
final _that = this;
switch (_that) {
case LoadTransferResult():
return load(_that);case LoadNextTransferPage():
return loadNextPage(_that);case RetryTransferResult():
return retry(_that);case ToggleFirstLeg():
return toggleFirstLeg(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadTransferResult value)?  load,TResult? Function( LoadNextTransferPage value)?  loadNextPage,TResult? Function( RetryTransferResult value)?  retry,TResult? Function( ToggleFirstLeg value)?  toggleFirstLeg,}){
final _that = this;
switch (_that) {
case LoadTransferResult() when load != null:
return load(_that);case LoadNextTransferPage() when loadNextPage != null:
return loadNextPage(_that);case RetryTransferResult() when retry != null:
return retry(_that);case ToggleFirstLeg() when toggleFirstLeg != null:
return toggleFirstLeg(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TransferQuery query)?  load,TResult Function()?  loadNextPage,TResult Function()?  retry,TResult Function( int index)?  toggleFirstLeg,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadTransferResult() when load != null:
return load(_that.query);case LoadNextTransferPage() when loadNextPage != null:
return loadNextPage();case RetryTransferResult() when retry != null:
return retry();case ToggleFirstLeg() when toggleFirstLeg != null:
return toggleFirstLeg(_that.index);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TransferQuery query)  load,required TResult Function()  loadNextPage,required TResult Function()  retry,required TResult Function( int index)  toggleFirstLeg,}) {final _that = this;
switch (_that) {
case LoadTransferResult():
return load(_that.query);case LoadNextTransferPage():
return loadNextPage();case RetryTransferResult():
return retry();case ToggleFirstLeg():
return toggleFirstLeg(_that.index);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TransferQuery query)?  load,TResult? Function()?  loadNextPage,TResult? Function()?  retry,TResult? Function( int index)?  toggleFirstLeg,}) {final _that = this;
switch (_that) {
case LoadTransferResult() when load != null:
return load(_that.query);case LoadNextTransferPage() when loadNextPage != null:
return loadNextPage();case RetryTransferResult() when retry != null:
return retry();case ToggleFirstLeg() when toggleFirstLeg != null:
return toggleFirstLeg(_that.index);case _:
  return null;

}
}

}

/// @nodoc


class LoadTransferResult implements TransferResultEvent {
  const LoadTransferResult(this.query);
  

 final  TransferQuery query;

/// Create a copy of TransferResultEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadTransferResultCopyWith<LoadTransferResult> get copyWith => _$LoadTransferResultCopyWithImpl<LoadTransferResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadTransferResult&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'TransferResultEvent.load(query: $query)';
}


}

/// @nodoc
abstract mixin class $LoadTransferResultCopyWith<$Res> implements $TransferResultEventCopyWith<$Res> {
  factory $LoadTransferResultCopyWith(LoadTransferResult value, $Res Function(LoadTransferResult) _then) = _$LoadTransferResultCopyWithImpl;
@useResult
$Res call({
 TransferQuery query
});


$TransferQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$LoadTransferResultCopyWithImpl<$Res>
    implements $LoadTransferResultCopyWith<$Res> {
  _$LoadTransferResultCopyWithImpl(this._self, this._then);

  final LoadTransferResult _self;
  final $Res Function(LoadTransferResult) _then;

/// Create a copy of TransferResultEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(LoadTransferResult(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as TransferQuery,
  ));
}

/// Create a copy of TransferResultEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferQueryCopyWith<$Res> get query {
  
  return $TransferQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

/// @nodoc


class LoadNextTransferPage implements TransferResultEvent {
  const LoadNextTransferPage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadNextTransferPage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultEvent.loadNextPage()';
}


}




/// @nodoc


class RetryTransferResult implements TransferResultEvent {
  const RetryTransferResult();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RetryTransferResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferResultEvent.retry()';
}


}




/// @nodoc


class ToggleFirstLeg implements TransferResultEvent {
  const ToggleFirstLeg(this.index);
  

 final  int index;

/// Create a copy of TransferResultEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToggleFirstLegCopyWith<ToggleFirstLeg> get copyWith => _$ToggleFirstLegCopyWithImpl<ToggleFirstLeg>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ToggleFirstLeg&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'TransferResultEvent.toggleFirstLeg(index: $index)';
}


}

/// @nodoc
abstract mixin class $ToggleFirstLegCopyWith<$Res> implements $TransferResultEventCopyWith<$Res> {
  factory $ToggleFirstLegCopyWith(ToggleFirstLeg value, $Res Function(ToggleFirstLeg) _then) = _$ToggleFirstLegCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$ToggleFirstLegCopyWithImpl<$Res>
    implements $ToggleFirstLegCopyWith<$Res> {
  _$ToggleFirstLegCopyWithImpl(this._self, this._then);

  final ToggleFirstLeg _self;
  final $Res Function(ToggleFirstLeg) _then;

/// Create a copy of TransferResultEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(ToggleFirstLeg(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
