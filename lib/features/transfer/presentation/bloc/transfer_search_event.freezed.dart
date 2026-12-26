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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RestoreMemory value)?  restoreMemory,TResult Function( LoadTransferStations value)?  loadTransferStations,TResult Function( SelectTransferStation value)?  selectTransferStation,TResult Function( StationsLoaded value)?  stationsLoaded,TResult Function( SelectTransferDeparture value)?  selectDepartureStation,TResult Function( SelectTransferArrival value)?  selectArrivalStation,TResult Function( ChangeDirection value)?  changeDirection,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RestoreMemory() when restoreMemory != null:
return restoreMemory(_that);case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations(_that);case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that);case StationsLoaded() when stationsLoaded != null:
return stationsLoaded(_that);case SelectTransferDeparture() when selectDepartureStation != null:
return selectDepartureStation(_that);case SelectTransferArrival() when selectArrivalStation != null:
return selectArrivalStation(_that);case ChangeDirection() when changeDirection != null:
return changeDirection(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RestoreMemory value)  restoreMemory,required TResult Function( LoadTransferStations value)  loadTransferStations,required TResult Function( SelectTransferStation value)  selectTransferStation,required TResult Function( StationsLoaded value)  stationsLoaded,required TResult Function( SelectTransferDeparture value)  selectDepartureStation,required TResult Function( SelectTransferArrival value)  selectArrivalStation,required TResult Function( ChangeDirection value)  changeDirection,}){
final _that = this;
switch (_that) {
case RestoreMemory():
return restoreMemory(_that);case LoadTransferStations():
return loadTransferStations(_that);case SelectTransferStation():
return selectTransferStation(_that);case StationsLoaded():
return stationsLoaded(_that);case SelectTransferDeparture():
return selectDepartureStation(_that);case SelectTransferArrival():
return selectArrivalStation(_that);case ChangeDirection():
return changeDirection(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RestoreMemory value)?  restoreMemory,TResult? Function( LoadTransferStations value)?  loadTransferStations,TResult? Function( SelectTransferStation value)?  selectTransferStation,TResult? Function( StationsLoaded value)?  stationsLoaded,TResult? Function( SelectTransferDeparture value)?  selectDepartureStation,TResult? Function( SelectTransferArrival value)?  selectArrivalStation,TResult? Function( ChangeDirection value)?  changeDirection,}){
final _that = this;
switch (_that) {
case RestoreMemory() when restoreMemory != null:
return restoreMemory(_that);case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations(_that);case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that);case StationsLoaded() when stationsLoaded != null:
return stationsLoaded(_that);case SelectTransferDeparture() when selectDepartureStation != null:
return selectDepartureStation(_that);case SelectTransferArrival() when selectArrivalStation != null:
return selectArrivalStation(_that);case ChangeDirection() when changeDirection != null:
return changeDirection(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  restoreMemory,TResult Function()?  loadTransferStations,TResult Function( TransferStation transferStation)?  selectTransferStation,TResult Function( List<Station> traStations,  List<Station> hsrStations)?  stationsLoaded,TResult Function( Station station)?  selectDepartureStation,TResult Function( Station station)?  selectArrivalStation,TResult Function( TransferDirection direction)?  changeDirection,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RestoreMemory() when restoreMemory != null:
return restoreMemory();case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations();case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that.transferStation);case StationsLoaded() when stationsLoaded != null:
return stationsLoaded(_that.traStations,_that.hsrStations);case SelectTransferDeparture() when selectDepartureStation != null:
return selectDepartureStation(_that.station);case SelectTransferArrival() when selectArrivalStation != null:
return selectArrivalStation(_that.station);case ChangeDirection() when changeDirection != null:
return changeDirection(_that.direction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  restoreMemory,required TResult Function()  loadTransferStations,required TResult Function( TransferStation transferStation)  selectTransferStation,required TResult Function( List<Station> traStations,  List<Station> hsrStations)  stationsLoaded,required TResult Function( Station station)  selectDepartureStation,required TResult Function( Station station)  selectArrivalStation,required TResult Function( TransferDirection direction)  changeDirection,}) {final _that = this;
switch (_that) {
case RestoreMemory():
return restoreMemory();case LoadTransferStations():
return loadTransferStations();case SelectTransferStation():
return selectTransferStation(_that.transferStation);case StationsLoaded():
return stationsLoaded(_that.traStations,_that.hsrStations);case SelectTransferDeparture():
return selectDepartureStation(_that.station);case SelectTransferArrival():
return selectArrivalStation(_that.station);case ChangeDirection():
return changeDirection(_that.direction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  restoreMemory,TResult? Function()?  loadTransferStations,TResult? Function( TransferStation transferStation)?  selectTransferStation,TResult? Function( List<Station> traStations,  List<Station> hsrStations)?  stationsLoaded,TResult? Function( Station station)?  selectDepartureStation,TResult? Function( Station station)?  selectArrivalStation,TResult? Function( TransferDirection direction)?  changeDirection,}) {final _that = this;
switch (_that) {
case RestoreMemory() when restoreMemory != null:
return restoreMemory();case LoadTransferStations() when loadTransferStations != null:
return loadTransferStations();case SelectTransferStation() when selectTransferStation != null:
return selectTransferStation(_that.transferStation);case StationsLoaded() when stationsLoaded != null:
return stationsLoaded(_that.traStations,_that.hsrStations);case SelectTransferDeparture() when selectDepartureStation != null:
return selectDepartureStation(_that.station);case SelectTransferArrival() when selectArrivalStation != null:
return selectArrivalStation(_that.station);case ChangeDirection() when changeDirection != null:
return changeDirection(_that.direction);case _:
  return null;

}
}

}

/// @nodoc


class RestoreMemory implements TransferSearchEvent {
  const RestoreMemory();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RestoreMemory);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TransferSearchEvent.restoreMemory()';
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

/// @nodoc


class StationsLoaded implements TransferSearchEvent {
  const StationsLoaded({required  List<Station> traStations, required  List<Station> hsrStations}): _traStations = traStations,_hsrStations = hsrStations;
  

 final  List<Station> _traStations;
 List<Station> get traStations {
  if (_traStations is EqualUnmodifiableListView) return _traStations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_traStations);
}

 final  List<Station> _hsrStations;
 List<Station> get hsrStations {
  if (_hsrStations is EqualUnmodifiableListView) return _hsrStations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hsrStations);
}


/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StationsLoadedCopyWith<StationsLoaded> get copyWith => _$StationsLoadedCopyWithImpl<StationsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StationsLoaded&&const DeepCollectionEquality().equals(other.traStations, _traStations)&&const DeepCollectionEquality().equals(other.hsrStations, _hsrStations));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_traStations),const DeepCollectionEquality().hash(_hsrStations));
}

@override
String toString() {
    return 'TransferSearchEvent.stationsLoaded(traStations: $traStations, hsrStations: $hsrStations)';
}


}

/// @nodoc
abstract mixin class $StationsLoadedCopyWith<$Res> implements $TransferSearchEventCopyWith<$Res> {
  factory $StationsLoadedCopyWith(StationsLoaded value, $Res Function(StationsLoaded) _then) = _$StationsLoadedCopyWithImpl;
@useResult
$Res call({
 List<Station> traStations, List<Station> hsrStations
});




}
/// @nodoc
class _$StationsLoadedCopyWithImpl<$Res>
    implements $StationsLoadedCopyWith<$Res> {
  _$StationsLoadedCopyWithImpl(this._self, this._then);

  final StationsLoaded _self;
  final $Res Function(StationsLoaded) _then;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? traStations = null,Object? hsrStations = null,}) {
  return _then(StationsLoaded(
traStations: null == traStations ? _self._traStations : traStations // ignore: cast_nullable_to_non_nullable
as List<Station>,hsrStations: null == hsrStations ? _self._hsrStations : hsrStations // ignore: cast_nullable_to_non_nullable
as List<Station>,
  ));
}


}

/// @nodoc


class SelectTransferDeparture implements TransferSearchEvent {
  const SelectTransferDeparture(this.station);
  

 final  Station station;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectTransferDepartureCopyWith<SelectTransferDeparture> get copyWith => _$SelectTransferDepartureCopyWithImpl<SelectTransferDeparture>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectTransferDeparture&&(identical(other.station, station) || other.station == station));
}


@override
int get hashCode {
    return Object.hash(runtimeType,station);
}

@override
String toString() {
    return 'TransferSearchEvent.selectDepartureStation(station: $station)';
}


}

/// @nodoc
abstract mixin class $SelectTransferDepartureCopyWith<$Res> implements $TransferSearchEventCopyWith<$Res> {
  factory $SelectTransferDepartureCopyWith(SelectTransferDeparture value, $Res Function(SelectTransferDeparture) _then) = _$SelectTransferDepartureCopyWithImpl;
@useResult
$Res call({
 Station station
});


$StationCopyWith<$Res> get station;

}
/// @nodoc
class _$SelectTransferDepartureCopyWithImpl<$Res>
    implements $SelectTransferDepartureCopyWith<$Res> {
  _$SelectTransferDepartureCopyWithImpl(this._self, this._then);

  final SelectTransferDeparture _self;
  final $Res Function(SelectTransferDeparture) _then;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? station = null,}) {
  return _then(SelectTransferDeparture(
null == station ? _self.station : station // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get station {
  
  return $StationCopyWith<$Res>(_self.station, (value) {
    return _then(_self.copyWith(station: value));
  });
}
}

/// @nodoc


class SelectTransferArrival implements TransferSearchEvent {
  const SelectTransferArrival(this.station);
  

 final  Station station;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectTransferArrivalCopyWith<SelectTransferArrival> get copyWith => _$SelectTransferArrivalCopyWithImpl<SelectTransferArrival>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectTransferArrival&&(identical(other.station, station) || other.station == station));
}


@override
int get hashCode {
    return Object.hash(runtimeType,station);
}

@override
String toString() {
    return 'TransferSearchEvent.selectArrivalStation(station: $station)';
}


}

/// @nodoc
abstract mixin class $SelectTransferArrivalCopyWith<$Res> implements $TransferSearchEventCopyWith<$Res> {
  factory $SelectTransferArrivalCopyWith(SelectTransferArrival value, $Res Function(SelectTransferArrival) _then) = _$SelectTransferArrivalCopyWithImpl;
@useResult
$Res call({
 Station station
});


$StationCopyWith<$Res> get station;

}
/// @nodoc
class _$SelectTransferArrivalCopyWithImpl<$Res>
    implements $SelectTransferArrivalCopyWith<$Res> {
  _$SelectTransferArrivalCopyWithImpl(this._self, this._then);

  final SelectTransferArrival _self;
  final $Res Function(SelectTransferArrival) _then;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? station = null,}) {
  return _then(SelectTransferArrival(
null == station ? _self.station : station // ignore: cast_nullable_to_non_nullable
as Station,
  ));
}

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StationCopyWith<$Res> get station {
  
  return $StationCopyWith<$Res>(_self.station, (value) {
    return _then(_self.copyWith(station: value));
  });
}
}

/// @nodoc


class ChangeDirection implements TransferSearchEvent {
  const ChangeDirection(this.direction);
  

 final  TransferDirection direction;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangeDirectionCopyWith<ChangeDirection> get copyWith => _$ChangeDirectionCopyWithImpl<ChangeDirection>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangeDirection&&(identical(other.direction, direction) || other.direction == direction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,direction);
}

@override
String toString() {
    return 'TransferSearchEvent.changeDirection(direction: $direction)';
}


}

/// @nodoc
abstract mixin class $ChangeDirectionCopyWith<$Res> implements $TransferSearchEventCopyWith<$Res> {
  factory $ChangeDirectionCopyWith(ChangeDirection value, $Res Function(ChangeDirection) _then) = _$ChangeDirectionCopyWithImpl;
@useResult
$Res call({
 TransferDirection direction
});




}
/// @nodoc
class _$ChangeDirectionCopyWithImpl<$Res>
    implements $ChangeDirectionCopyWith<$Res> {
  _$ChangeDirectionCopyWithImpl(this._self, this._then);

  final ChangeDirection _self;
  final $Res Function(ChangeDirection) _then;

/// Create a copy of TransferSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? direction = null,}) {
  return _then(ChangeDirection(
null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as TransferDirection,
  ));
}


}

// dart format on
