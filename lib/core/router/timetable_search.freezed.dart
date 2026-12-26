// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timetable_search.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TimetableSearch {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimetableSearch);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TimetableSearch()';
}


}

/// @nodoc
class $TimetableSearchCopyWith<$Res>  {
$TimetableSearchCopyWith(TimetableSearch _, $Res Function(TimetableSearch) __);
}


/// Adds pattern-matching-related methods to [TimetableSearch].
extension TimetableSearchPatterns on TimetableSearch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SingleRailwaySearch value)?  singleRailway,TResult Function( TransferSearch value)?  transfer,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SingleRailwaySearch() when singleRailway != null:
return singleRailway(_that);case TransferSearch() when transfer != null:
return transfer(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SingleRailwaySearch value)  singleRailway,required TResult Function( TransferSearch value)  transfer,}){
final _that = this;
switch (_that) {
case SingleRailwaySearch():
return singleRailway(_that);case TransferSearch():
return transfer(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SingleRailwaySearch value)?  singleRailway,TResult? Function( TransferSearch value)?  transfer,}){
final _that = this;
switch (_that) {
case SingleRailwaySearch() when singleRailway != null:
return singleRailway(_that);case TransferSearch() when transfer != null:
return transfer(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( RailwayType type,  String origin,  String destination,  String originName,  String destinationName,  String date,  String time)?  singleRailway,TResult Function( TransferQuery query)?  transfer,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SingleRailwaySearch() when singleRailway != null:
return singleRailway(_that.type,_that.origin,_that.destination,_that.originName,_that.destinationName,_that.date,_that.time);case TransferSearch() when transfer != null:
return transfer(_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( RailwayType type,  String origin,  String destination,  String originName,  String destinationName,  String date,  String time)  singleRailway,required TResult Function( TransferQuery query)  transfer,}) {final _that = this;
switch (_that) {
case SingleRailwaySearch():
return singleRailway(_that.type,_that.origin,_that.destination,_that.originName,_that.destinationName,_that.date,_that.time);case TransferSearch():
return transfer(_that.query);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( RailwayType type,  String origin,  String destination,  String originName,  String destinationName,  String date,  String time)?  singleRailway,TResult? Function( TransferQuery query)?  transfer,}) {final _that = this;
switch (_that) {
case SingleRailwaySearch() when singleRailway != null:
return singleRailway(_that.type,_that.origin,_that.destination,_that.originName,_that.destinationName,_that.date,_that.time);case TransferSearch() when transfer != null:
return transfer(_that.query);case _:
  return null;

}
}

}

/// @nodoc


class SingleRailwaySearch extends TimetableSearch {
  const SingleRailwaySearch({required this.type, required this.origin, required this.destination, required this.originName, required this.destinationName, required this.date, required this.time}): super._();
  

 final  RailwayType type;
 final  String origin;
 final  String destination;
 final  String originName;
 final  String destinationName;
/// `yyyy-MM-dd`。
 final  String date;
/// `HH:mm`。
 final  String time;

/// Create a copy of TimetableSearch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SingleRailwaySearchCopyWith<SingleRailwaySearch> get copyWith => _$SingleRailwaySearchCopyWithImpl<SingleRailwaySearch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SingleRailwaySearch&&(identical(other.type, type) || other.type == type)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.originName, originName) || other.originName == originName)&&(identical(other.destinationName, destinationName) || other.destinationName == destinationName)&&(identical(other.date, date) || other.date == date)&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,origin,destination,originName,destinationName,date,time);
}

@override
String toString() {
    return 'TimetableSearch.singleRailway(type: $type, origin: $origin, destination: $destination, originName: $originName, destinationName: $destinationName, date: $date, time: $time)';
}


}

/// @nodoc
abstract mixin class $SingleRailwaySearchCopyWith<$Res> implements $TimetableSearchCopyWith<$Res> {
  factory $SingleRailwaySearchCopyWith(SingleRailwaySearch value, $Res Function(SingleRailwaySearch) _then) = _$SingleRailwaySearchCopyWithImpl;
@useResult
$Res call({
 RailwayType type, String origin, String destination, String originName, String destinationName, String date, String time
});




}
/// @nodoc
class _$SingleRailwaySearchCopyWithImpl<$Res>
    implements $SingleRailwaySearchCopyWith<$Res> {
  _$SingleRailwaySearchCopyWithImpl(this._self, this._then);

  final SingleRailwaySearch _self;
  final $Res Function(SingleRailwaySearch) _then;

/// Create a copy of TimetableSearch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? type = null,Object? origin = null,Object? destination = null,Object? originName = null,Object? destinationName = null,Object? date = null,Object? time = null,}) {
  return _then(SingleRailwaySearch(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RailwayType,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as String,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as String,originName: null == originName ? _self.originName : originName // ignore: cast_nullable_to_non_nullable
as String,destinationName: null == destinationName ? _self.destinationName : destinationName // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TransferSearch extends TimetableSearch {
  const TransferSearch(this.query): super._();
  

 final  TransferQuery query;

/// Create a copy of TimetableSearch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransferSearchCopyWith<TransferSearch> get copyWith => _$TransferSearchCopyWithImpl<TransferSearch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TransferSearch&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'TimetableSearch.transfer(query: $query)';
}


}

/// @nodoc
abstract mixin class $TransferSearchCopyWith<$Res> implements $TimetableSearchCopyWith<$Res> {
  factory $TransferSearchCopyWith(TransferSearch value, $Res Function(TransferSearch) _then) = _$TransferSearchCopyWithImpl;
@useResult
$Res call({
 TransferQuery query
});


$TransferQueryCopyWith<$Res> get query;

}
/// @nodoc
class _$TransferSearchCopyWithImpl<$Res>
    implements $TransferSearchCopyWith<$Res> {
  _$TransferSearchCopyWithImpl(this._self, this._then);

  final TransferSearch _self;
  final $Res Function(TransferSearch) _then;

/// Create a copy of TimetableSearch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(TransferSearch(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as TransferQuery,
  ));
}

/// Create a copy of TimetableSearch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransferQueryCopyWith<$Res> get query {
  
  return $TransferQueryCopyWith<$Res>(_self.query, (value) {
    return _then(_self.copyWith(query: value));
  });
}
}

// dart format on
