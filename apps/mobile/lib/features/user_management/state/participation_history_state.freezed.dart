// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participation_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ParticipationHistoryState {

 List<ParticipationEventModel> get events; List<ParticipationSummaryModel> get bookings; bool get hasMore; bool get loadingMore; String? get loadMoreError;
/// Create a copy of ParticipationHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipationHistoryStateCopyWith<ParticipationHistoryState> get copyWith => _$ParticipationHistoryStateCopyWithImpl<ParticipationHistoryState>(this as ParticipationHistoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParticipationHistoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationHistoryState&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.bookings, _this.bookings)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreError, _this.loadMoreError) || other.loadMoreError == _this.loadMoreError));
}


@override
int get hashCode {
  final _this = this as ParticipationHistoryState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.bookings),_this.hasMore,_this.loadingMore,_this.loadMoreError);
}

@override
String toString() {
  final _this = this as ParticipationHistoryState;
  return 'ParticipationHistoryState(events: ${_this.events}, bookings: ${_this.bookings}, hasMore: ${_this.hasMore}, loadingMore: ${_this.loadingMore}, loadMoreError: ${_this.loadMoreError})';
}


}

/// @nodoc
abstract mixin class $ParticipationHistoryStateCopyWith<$Res>  {
  factory $ParticipationHistoryStateCopyWith(ParticipationHistoryState value, $Res Function(ParticipationHistoryState) _then) = _$ParticipationHistoryStateCopyWithImpl;
@useResult
$Res call({
 List<ParticipationEventModel> events, List<ParticipationSummaryModel> bookings, bool hasMore, bool loadingMore, String? loadMoreError
});




}
/// @nodoc
class _$ParticipationHistoryStateCopyWithImpl<$Res>
    implements $ParticipationHistoryStateCopyWith<$Res> {
  _$ParticipationHistoryStateCopyWithImpl(this._self, this._then);

  final ParticipationHistoryState _self;
  final $Res Function(ParticipationHistoryState) _then;

/// Create a copy of ParticipationHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? events = null,Object? bookings = null,Object? hasMore = null,Object? loadingMore = null,Object? loadMoreError = freezed,}) {
  return _then(ParticipationHistoryState(
events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<ParticipationEventModel>,bookings: null == bookings ? _self.bookings : bookings // ignore: cast_nullable_to_non_nullable
as List<ParticipationSummaryModel>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParticipationHistoryState].
extension ParticipationHistoryStatePatterns on ParticipationHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParticipationHistoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParticipationHistoryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParticipationHistoryState value)  $default,){
final _that = this;
switch (_that) {
case _ParticipationHistoryState():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParticipationHistoryState value)?  $default,){
final _that = this;
switch (_that) {
case _ParticipationHistoryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ParticipationEventModel> events,  List<ParticipationSummaryModel> bookings,  bool hasMore,  bool loadingMore,  String? loadMoreError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParticipationHistoryState() when $default != null:
return $default(_that.events,_that.bookings,_that.hasMore,_that.loadingMore,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ParticipationEventModel> events,  List<ParticipationSummaryModel> bookings,  bool hasMore,  bool loadingMore,  String? loadMoreError)  $default,) {final _that = this;
switch (_that) {
case _ParticipationHistoryState():
return $default(_that.events,_that.bookings,_that.hasMore,_that.loadingMore,_that.loadMoreError);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ParticipationEventModel> events,  List<ParticipationSummaryModel> bookings,  bool hasMore,  bool loadingMore,  String? loadMoreError)?  $default,) {final _that = this;
switch (_that) {
case _ParticipationHistoryState() when $default != null:
return $default(_that.events,_that.bookings,_that.hasMore,_that.loadingMore,_that.loadMoreError);case _:
  return null;

}
}

}

/// @nodoc


class _ParticipationHistoryState implements ParticipationHistoryState {
  const _ParticipationHistoryState({ List<ParticipationEventModel> events = const [],  List<ParticipationSummaryModel> bookings = const [], this.hasMore = false, this.loadingMore = false, this.loadMoreError}): _events = events,_bookings = bookings;
  

 final  List<ParticipationEventModel> _events;
@override@JsonKey() List<ParticipationEventModel> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

 final  List<ParticipationSummaryModel> _bookings;
@override@JsonKey() List<ParticipationSummaryModel> get bookings {
  if (_bookings is EqualUnmodifiableListView) return _bookings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bookings);
}

@override@JsonKey() final  bool hasMore;
@override@JsonKey() final  bool loadingMore;
@override final  String? loadMoreError;

/// Create a copy of ParticipationHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipationHistoryStateCopyWith<_ParticipationHistoryState> get copyWith => __$ParticipationHistoryStateCopyWithImpl<_ParticipationHistoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipationHistoryState&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.bookings, _bookings)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreError, loadMoreError) || other.loadMoreError == loadMoreError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_bookings),hasMore,loadingMore,loadMoreError);
}

@override
String toString() {
    return 'ParticipationHistoryState(events: $events, bookings: $bookings, hasMore: $hasMore, loadingMore: $loadingMore, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class _$ParticipationHistoryStateCopyWith<$Res> implements $ParticipationHistoryStateCopyWith<$Res> {
  factory _$ParticipationHistoryStateCopyWith(_ParticipationHistoryState value, $Res Function(_ParticipationHistoryState) _then) = __$ParticipationHistoryStateCopyWithImpl;
@override @useResult
$Res call({
 List<ParticipationEventModel> events, List<ParticipationSummaryModel> bookings, bool hasMore, bool loadingMore, String? loadMoreError
});




}
/// @nodoc
class __$ParticipationHistoryStateCopyWithImpl<$Res>
    implements _$ParticipationHistoryStateCopyWith<$Res> {
  __$ParticipationHistoryStateCopyWithImpl(this._self, this._then);

  final _ParticipationHistoryState _self;
  final $Res Function(_ParticipationHistoryState) _then;

/// Create a copy of ParticipationHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? events = null,Object? bookings = null,Object? hasMore = null,Object? loadingMore = null,Object? loadMoreError = freezed,}) {
  return _then(_ParticipationHistoryState(
events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<ParticipationEventModel>,bookings: null == bookings ? _self._bookings : bookings // ignore: cast_nullable_to_non_nullable
as List<ParticipationSummaryModel>,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
