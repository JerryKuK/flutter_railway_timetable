// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {

 RailwayType get railwayType;/// 切換列目前是不是在「轉乘」；轉乘不是鐵路系統，[railwayType] 維持原值。
 bool get isTransfer; String get departureStation; String get departureStationId; String get arrivalStation; String get arrivalStationId; String get date; String get time;/// 這次開 App 期間旅客改過日期或時間；沒改過時，首頁每次出現都換成當下的。
 bool get isDateTimePicked; List<RecentSearch> get recentSearches;/// 這次開 App 期間最後一次送出的查詢，台鐵、高鐵、轉乘共用一筆；還沒查過時是 null。
 TimetableSearch? get lastSearch;/// 這次開 App 送出查詢的次數。同一筆查詢再送一次也會加一，頁面看到它變了就換頁。
 int get searchesSubmitted; List<Station> get traStations; List<Station> get hsrStations; bool get isLoadingStations; String? get stationsError;
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeStateCopyWith<HomeState> get copyWith => _$HomeStateCopyWithImpl<HomeState>(this as HomeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState&&(identical(other.railwayType, _this.railwayType) || other.railwayType == _this.railwayType)&&(identical(other.isTransfer, _this.isTransfer) || other.isTransfer == _this.isTransfer)&&(identical(other.departureStation, _this.departureStation) || other.departureStation == _this.departureStation)&&(identical(other.departureStationId, _this.departureStationId) || other.departureStationId == _this.departureStationId)&&(identical(other.arrivalStation, _this.arrivalStation) || other.arrivalStation == _this.arrivalStation)&&(identical(other.arrivalStationId, _this.arrivalStationId) || other.arrivalStationId == _this.arrivalStationId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.isDateTimePicked, _this.isDateTimePicked) || other.isDateTimePicked == _this.isDateTimePicked)&&const DeepCollectionEquality().equals(other.recentSearches, _this.recentSearches)&&(identical(other.lastSearch, _this.lastSearch) || other.lastSearch == _this.lastSearch)&&(identical(other.searchesSubmitted, _this.searchesSubmitted) || other.searchesSubmitted == _this.searchesSubmitted)&&const DeepCollectionEquality().equals(other.traStations, _this.traStations)&&const DeepCollectionEquality().equals(other.hsrStations, _this.hsrStations)&&(identical(other.isLoadingStations, _this.isLoadingStations) || other.isLoadingStations == _this.isLoadingStations)&&(identical(other.stationsError, _this.stationsError) || other.stationsError == _this.stationsError));
}


@override
int get hashCode {
  final _this = this as HomeState;
  return Object.hash(runtimeType,_this.railwayType,_this.isTransfer,_this.departureStation,_this.departureStationId,_this.arrivalStation,_this.arrivalStationId,_this.date,_this.time,_this.isDateTimePicked,const DeepCollectionEquality().hash(_this.recentSearches),_this.lastSearch,_this.searchesSubmitted,const DeepCollectionEquality().hash(_this.traStations),const DeepCollectionEquality().hash(_this.hsrStations),_this.isLoadingStations,_this.stationsError);
}

@override
String toString() {
  final _this = this as HomeState;
  return 'HomeState(railwayType: ${_this.railwayType}, isTransfer: ${_this.isTransfer}, departureStation: ${_this.departureStation}, departureStationId: ${_this.departureStationId}, arrivalStation: ${_this.arrivalStation}, arrivalStationId: ${_this.arrivalStationId}, date: ${_this.date}, time: ${_this.time}, isDateTimePicked: ${_this.isDateTimePicked}, recentSearches: ${_this.recentSearches}, lastSearch: ${_this.lastSearch}, searchesSubmitted: ${_this.searchesSubmitted}, traStations: ${_this.traStations}, hsrStations: ${_this.hsrStations}, isLoadingStations: ${_this.isLoadingStations}, stationsError: ${_this.stationsError})';
}


}

/// @nodoc
abstract mixin class $HomeStateCopyWith<$Res>  {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) _then) = _$HomeStateCopyWithImpl;
@useResult
$Res call({
 RailwayType railwayType, bool isTransfer, String departureStation, String departureStationId, String arrivalStation, String arrivalStationId, String date, String time, bool isDateTimePicked, List<RecentSearch> recentSearches, TimetableSearch? lastSearch, int searchesSubmitted, List<Station> traStations, List<Station> hsrStations, bool isLoadingStations, String? stationsError
});


$TimetableSearchCopyWith<$Res>? get lastSearch;

}
/// @nodoc
class _$HomeStateCopyWithImpl<$Res>
    implements $HomeStateCopyWith<$Res> {
  _$HomeStateCopyWithImpl(this._self, this._then);

  final HomeState _self;
  final $Res Function(HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? railwayType = null,Object? isTransfer = null,Object? departureStation = null,Object? departureStationId = null,Object? arrivalStation = null,Object? arrivalStationId = null,Object? date = null,Object? time = null,Object? isDateTimePicked = null,Object? recentSearches = null,Object? lastSearch = freezed,Object? searchesSubmitted = null,Object? traStations = null,Object? hsrStations = null,Object? isLoadingStations = null,Object? stationsError = freezed,}) {
  return _then(HomeState(
railwayType: null == railwayType ? _self.railwayType : railwayType // ignore: cast_nullable_to_non_nullable
as RailwayType,isTransfer: null == isTransfer ? _self.isTransfer : isTransfer // ignore: cast_nullable_to_non_nullable
as bool,departureStation: null == departureStation ? _self.departureStation : departureStation // ignore: cast_nullable_to_non_nullable
as String,departureStationId: null == departureStationId ? _self.departureStationId : departureStationId // ignore: cast_nullable_to_non_nullable
as String,arrivalStation: null == arrivalStation ? _self.arrivalStation : arrivalStation // ignore: cast_nullable_to_non_nullable
as String,arrivalStationId: null == arrivalStationId ? _self.arrivalStationId : arrivalStationId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,isDateTimePicked: null == isDateTimePicked ? _self.isDateTimePicked : isDateTimePicked // ignore: cast_nullable_to_non_nullable
as bool,recentSearches: null == recentSearches ? _self.recentSearches : recentSearches // ignore: cast_nullable_to_non_nullable
as List<RecentSearch>,lastSearch: freezed == lastSearch ? _self.lastSearch : lastSearch // ignore: cast_nullable_to_non_nullable
as TimetableSearch?,searchesSubmitted: null == searchesSubmitted ? _self.searchesSubmitted : searchesSubmitted // ignore: cast_nullable_to_non_nullable
as int,traStations: null == traStations ? _self.traStations : traStations // ignore: cast_nullable_to_non_nullable
as List<Station>,hsrStations: null == hsrStations ? _self.hsrStations : hsrStations // ignore: cast_nullable_to_non_nullable
as List<Station>,isLoadingStations: null == isLoadingStations ? _self.isLoadingStations : isLoadingStations // ignore: cast_nullable_to_non_nullable
as bool,stationsError: freezed == stationsError ? _self.stationsError : stationsError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimetableSearchCopyWith<$Res>? get lastSearch {
    if (_self.lastSearch == null) {
    return null;
  }

  return $TimetableSearchCopyWith<$Res>(_self.lastSearch!, (value) {
    return _then(_self.copyWith(lastSearch: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeState value)  $default,){
final _that = this;
switch (_that) {
case _HomeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RailwayType railwayType,  bool isTransfer,  String departureStation,  String departureStationId,  String arrivalStation,  String arrivalStationId,  String date,  String time,  bool isDateTimePicked,  List<RecentSearch> recentSearches,  TimetableSearch? lastSearch,  int searchesSubmitted,  List<Station> traStations,  List<Station> hsrStations,  bool isLoadingStations,  String? stationsError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.railwayType,_that.isTransfer,_that.departureStation,_that.departureStationId,_that.arrivalStation,_that.arrivalStationId,_that.date,_that.time,_that.isDateTimePicked,_that.recentSearches,_that.lastSearch,_that.searchesSubmitted,_that.traStations,_that.hsrStations,_that.isLoadingStations,_that.stationsError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RailwayType railwayType,  bool isTransfer,  String departureStation,  String departureStationId,  String arrivalStation,  String arrivalStationId,  String date,  String time,  bool isDateTimePicked,  List<RecentSearch> recentSearches,  TimetableSearch? lastSearch,  int searchesSubmitted,  List<Station> traStations,  List<Station> hsrStations,  bool isLoadingStations,  String? stationsError)  $default,) {final _that = this;
switch (_that) {
case _HomeState():
return $default(_that.railwayType,_that.isTransfer,_that.departureStation,_that.departureStationId,_that.arrivalStation,_that.arrivalStationId,_that.date,_that.time,_that.isDateTimePicked,_that.recentSearches,_that.lastSearch,_that.searchesSubmitted,_that.traStations,_that.hsrStations,_that.isLoadingStations,_that.stationsError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RailwayType railwayType,  bool isTransfer,  String departureStation,  String departureStationId,  String arrivalStation,  String arrivalStationId,  String date,  String time,  bool isDateTimePicked,  List<RecentSearch> recentSearches,  TimetableSearch? lastSearch,  int searchesSubmitted,  List<Station> traStations,  List<Station> hsrStations,  bool isLoadingStations,  String? stationsError)?  $default,) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.railwayType,_that.isTransfer,_that.departureStation,_that.departureStationId,_that.arrivalStation,_that.arrivalStationId,_that.date,_that.time,_that.isDateTimePicked,_that.recentSearches,_that.lastSearch,_that.searchesSubmitted,_that.traStations,_that.hsrStations,_that.isLoadingStations,_that.stationsError);case _:
  return null;

}
}

}

/// @nodoc


class _HomeState implements HomeState {
  const _HomeState({this.railwayType = RailwayType.tra, this.isTransfer = false, required this.departureStation, required this.departureStationId, required this.arrivalStation, required this.arrivalStationId, required this.date, required this.time, this.isDateTimePicked = false,  List<RecentSearch> recentSearches = const [], this.lastSearch, this.searchesSubmitted = 0,  List<Station> traStations = const [],  List<Station> hsrStations = const [], this.isLoadingStations = false, this.stationsError}): _recentSearches = recentSearches,_traStations = traStations,_hsrStations = hsrStations;
  

@override@JsonKey() final  RailwayType railwayType;
/// 切換列目前是不是在「轉乘」；轉乘不是鐵路系統，[railwayType] 維持原值。
@override@JsonKey() final  bool isTransfer;
@override final  String departureStation;
@override final  String departureStationId;
@override final  String arrivalStation;
@override final  String arrivalStationId;
@override final  String date;
@override final  String time;
/// 這次開 App 期間旅客改過日期或時間；沒改過時，首頁每次出現都換成當下的。
@override@JsonKey() final  bool isDateTimePicked;
 final  List<RecentSearch> _recentSearches;
@override@JsonKey() List<RecentSearch> get recentSearches {
  if (_recentSearches is EqualUnmodifiableListView) return _recentSearches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentSearches);
}

/// 這次開 App 期間最後一次送出的查詢，台鐵、高鐵、轉乘共用一筆；還沒查過時是 null。
@override final  TimetableSearch? lastSearch;
/// 這次開 App 送出查詢的次數。同一筆查詢再送一次也會加一，頁面看到它變了就換頁。
@override@JsonKey() final  int searchesSubmitted;
 final  List<Station> _traStations;
@override@JsonKey() List<Station> get traStations {
  if (_traStations is EqualUnmodifiableListView) return _traStations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_traStations);
}

 final  List<Station> _hsrStations;
@override@JsonKey() List<Station> get hsrStations {
  if (_hsrStations is EqualUnmodifiableListView) return _hsrStations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hsrStations);
}

@override@JsonKey() final  bool isLoadingStations;
@override final  String? stationsError;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeStateCopyWith<_HomeState> get copyWith => __$HomeStateCopyWithImpl<_HomeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeState&&(identical(other.railwayType, railwayType) || other.railwayType == railwayType)&&(identical(other.isTransfer, isTransfer) || other.isTransfer == isTransfer)&&(identical(other.departureStation, departureStation) || other.departureStation == departureStation)&&(identical(other.departureStationId, departureStationId) || other.departureStationId == departureStationId)&&(identical(other.arrivalStation, arrivalStation) || other.arrivalStation == arrivalStation)&&(identical(other.arrivalStationId, arrivalStationId) || other.arrivalStationId == arrivalStationId)&&(identical(other.date, date) || other.date == date)&&(identical(other.time, time) || other.time == time)&&(identical(other.isDateTimePicked, isDateTimePicked) || other.isDateTimePicked == isDateTimePicked)&&const DeepCollectionEquality().equals(other.recentSearches, _recentSearches)&&(identical(other.lastSearch, lastSearch) || other.lastSearch == lastSearch)&&(identical(other.searchesSubmitted, searchesSubmitted) || other.searchesSubmitted == searchesSubmitted)&&const DeepCollectionEquality().equals(other.traStations, _traStations)&&const DeepCollectionEquality().equals(other.hsrStations, _hsrStations)&&(identical(other.isLoadingStations, isLoadingStations) || other.isLoadingStations == isLoadingStations)&&(identical(other.stationsError, stationsError) || other.stationsError == stationsError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,railwayType,isTransfer,departureStation,departureStationId,arrivalStation,arrivalStationId,date,time,isDateTimePicked,const DeepCollectionEquality().hash(_recentSearches),lastSearch,searchesSubmitted,const DeepCollectionEquality().hash(_traStations),const DeepCollectionEquality().hash(_hsrStations),isLoadingStations,stationsError);
}

@override
String toString() {
    return 'HomeState(railwayType: $railwayType, isTransfer: $isTransfer, departureStation: $departureStation, departureStationId: $departureStationId, arrivalStation: $arrivalStation, arrivalStationId: $arrivalStationId, date: $date, time: $time, isDateTimePicked: $isDateTimePicked, recentSearches: $recentSearches, lastSearch: $lastSearch, searchesSubmitted: $searchesSubmitted, traStations: $traStations, hsrStations: $hsrStations, isLoadingStations: $isLoadingStations, stationsError: $stationsError)';
}


}

/// @nodoc
abstract mixin class _$HomeStateCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$HomeStateCopyWith(_HomeState value, $Res Function(_HomeState) _then) = __$HomeStateCopyWithImpl;
@override @useResult
$Res call({
 RailwayType railwayType, bool isTransfer, String departureStation, String departureStationId, String arrivalStation, String arrivalStationId, String date, String time, bool isDateTimePicked, List<RecentSearch> recentSearches, TimetableSearch? lastSearch, int searchesSubmitted, List<Station> traStations, List<Station> hsrStations, bool isLoadingStations, String? stationsError
});


@override $TimetableSearchCopyWith<$Res>? get lastSearch;

}
/// @nodoc
class __$HomeStateCopyWithImpl<$Res>
    implements _$HomeStateCopyWith<$Res> {
  __$HomeStateCopyWithImpl(this._self, this._then);

  final _HomeState _self;
  final $Res Function(_HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? railwayType = null,Object? isTransfer = null,Object? departureStation = null,Object? departureStationId = null,Object? arrivalStation = null,Object? arrivalStationId = null,Object? date = null,Object? time = null,Object? isDateTimePicked = null,Object? recentSearches = null,Object? lastSearch = freezed,Object? searchesSubmitted = null,Object? traStations = null,Object? hsrStations = null,Object? isLoadingStations = null,Object? stationsError = freezed,}) {
  return _then(_HomeState(
railwayType: null == railwayType ? _self.railwayType : railwayType // ignore: cast_nullable_to_non_nullable
as RailwayType,isTransfer: null == isTransfer ? _self.isTransfer : isTransfer // ignore: cast_nullable_to_non_nullable
as bool,departureStation: null == departureStation ? _self.departureStation : departureStation // ignore: cast_nullable_to_non_nullable
as String,departureStationId: null == departureStationId ? _self.departureStationId : departureStationId // ignore: cast_nullable_to_non_nullable
as String,arrivalStation: null == arrivalStation ? _self.arrivalStation : arrivalStation // ignore: cast_nullable_to_non_nullable
as String,arrivalStationId: null == arrivalStationId ? _self.arrivalStationId : arrivalStationId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,isDateTimePicked: null == isDateTimePicked ? _self.isDateTimePicked : isDateTimePicked // ignore: cast_nullable_to_non_nullable
as bool,recentSearches: null == recentSearches ? _self._recentSearches : recentSearches // ignore: cast_nullable_to_non_nullable
as List<RecentSearch>,lastSearch: freezed == lastSearch ? _self.lastSearch : lastSearch // ignore: cast_nullable_to_non_nullable
as TimetableSearch?,searchesSubmitted: null == searchesSubmitted ? _self.searchesSubmitted : searchesSubmitted // ignore: cast_nullable_to_non_nullable
as int,traStations: null == traStations ? _self._traStations : traStations // ignore: cast_nullable_to_non_nullable
as List<Station>,hsrStations: null == hsrStations ? _self._hsrStations : hsrStations // ignore: cast_nullable_to_non_nullable
as List<Station>,isLoadingStations: null == isLoadingStations ? _self.isLoadingStations : isLoadingStations // ignore: cast_nullable_to_non_nullable
as bool,stationsError: freezed == stationsError ? _self.stationsError : stationsError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimetableSearchCopyWith<$Res>? get lastSearch {
    if (_self.lastSearch == null) {
    return null;
  }

  return $TimetableSearchCopyWith<$Res>(_self.lastSearch!, (value) {
    return _then(_self.copyWith(lastSearch: value));
  });
}
}

// dart format on
