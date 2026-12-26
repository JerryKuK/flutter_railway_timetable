// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transfer_search_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransferSearchEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferSearchEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferSearchEvent()';
}


}

/// @nodoc
class $TransferSearchEventCopyWith<$Res>  {
$TransferSearchEventCopyWith(TransferSearchEvent _, $Res Function(TransferSearchEvent) __);
}


/// Adds pattern-matching-related methods to [TransferSearchEvent].
extension TransferSearchEventPatterns on TransferSearchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoadTransferStations value)?  loadTransferStations,TResult Function( SelectTransferStation value)?  selectTransferStation,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations(_that);case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoadTransferStations value)  loadTransferStations,required TResult Function( SelectTransferStation value)  selectTransferStation,}){
final _that = this;
switch (_that) {
case LoadTransferStations():
return loadTransferStations(_that);case SelectTransferStation():
return selectTransferStation(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoadTransferStations value)?  loadTransferStations,TResult? Function( SelectTransferStation value)?  selectTransferStation,}){
final _that = this;
switch (_that) {
case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations(_that);case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loadTransferStations,TResult Function( TransferStation transferStation)?  selectTransferStation,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations();case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that.transferStation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loadTransferStations,required TResult Function( TransferStation transferStation)  selectTransferStation,}) {final _that = this;
switch (_that) {
case LoadTransferStations():
return loadTransferStations();case SelectTransferStation():
return selectTransferStation(_that.transferStation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loadTransferStations,TResult? Function( TransferStation transferStation)?  selectTransferStation,}) {final _that = this;
switch (_that) {
case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations();case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that.transferStation);case _:
  return null;

}
}

}

/// @nodoc


class LoadTransferStations implements TransferSearchEvent {
  const LoadTransferStations();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoadTransferStations);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferSearchEvent.loadTransferStations()';
}


}




/// @nodoc


class SelectTransferStation implements TransferSearchEvent {
  const SelectTransferStation(this.transferStation);
  

 final  TransferStation transferStation;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectTransferStationCopyWith<SelectTransferStation> get copyWith => _$SelectTransferStationCopyWithImpl<SelectTransferStation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectTransferStation&&(identical(other.transferStation, transferStation) || other.transferStation == transferStation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,transferStation);
}

@override
String toString() {
    return 'TransferSearchEvent.selectTransferStation(transferStation: $transferStation)';
}


}

/// @nodoc
abstract mixin class $SelectTransferStationCopyWith<$Res> implements $TransferSearchEventCopyWith<$Res> {
  factory $SelectTransferStationCopyWith(SelectTransferStation value, $Res Function(SelectTransferStation) _then) = _$SelectTransferStationCopyWithImpl;
@useResult
$Res call({
 TransferStation transferStation
});


$TransferStationCopyWith<$Res> get transferStation;

}
/// @nodoc
class _$SelectTransferStationCopyWithImpl<$Res>
    implements $SelectTransferStationCopyWith<$Res> {
  _$SelectTransferStationCopyWithImpl(this._self, this._then);

  final SelectTransferStation _self;
  final $Res Function(SelectTransferStation) _then;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? transferStation = null,}) {
  return _then(SelectTransferStation(
null == transferStation ? _self.transferStation : transferStation // ignore: cast_nullable_to_non_nullable
as TransferStation,
  ));
}

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferStationCopyWith<$Res> get transferStation {
  
  return $TransferStationCopyWith<$Res>(_self.transferStation, (value) {
    return _then(_self.copyWith(transferStation: value));
  });
}
}

// dart format on
