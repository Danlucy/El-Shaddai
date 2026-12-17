// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participant_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipantState {

 String? get userId; String? get bookingId; bool get isSubmitting;
/// Create a copy of ParticipantState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipantStateCopyWith<ParticipantState> get copyWith => _$ParticipantStateCopyWithImpl<ParticipantState>(this as ParticipantState, _$identity);

  /// Serializes this ParticipantState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParticipantState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipantState&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.isSubmitting, _this.isSubmitting) || other.isSubmitting == _this.isSubmitting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParticipantState;
  return Object.hash(runtimeType,_this.userId,_this.bookingId,_this.isSubmitting);
}

@override
String toString() {
  final _this = this as ParticipantState;
  return 'ParticipantState(userId: ${_this.userId}, bookingId: ${_this.bookingId}, isSubmitting: ${_this.isSubmitting})';
}


}

/// @nodoc
abstract mixin class $ParticipantStateCopyWith<$Res>  {
  factory $ParticipantStateCopyWith(ParticipantState value, $Res Function(ParticipantState) _then) = _$ParticipantStateCopyWithImpl;
@useResult
$Res call({
 String? userId, String? bookingId, bool isSubmitting
});




}
/// @nodoc
class _$ParticipantStateCopyWithImpl<$Res>
    implements $ParticipantStateCopyWith<$Res> {
  _$ParticipantStateCopyWithImpl(this._self, this._then);

  final ParticipantState _self;
  final $Res Function(ParticipantState) _then;

/// Create a copy of ParticipantState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? bookingId = freezed,Object? isSubmitting = null,}) {
  return _then(ParticipantState(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ParticipantState].
extension ParticipantStatePatterns on ParticipantState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParticipantState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParticipantState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParticipantState value)  $default,){
final _that = this;
switch (_that) {
case _ParticipantState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParticipantState value)?  $default,){
final _that = this;
switch (_that) {
case _ParticipantState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? userId,  String? bookingId,  bool isSubmitting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParticipantState() when $default != null:
return $default(_that.userId,_that.bookingId,_that.isSubmitting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? userId,  String? bookingId,  bool isSubmitting)  $default,) {final _that = this;
switch (_that) {
case _ParticipantState():
return $default(_that.userId,_that.bookingId,_that.isSubmitting);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? userId,  String? bookingId,  bool isSubmitting)?  $default,) {final _that = this;
switch (_that) {
case _ParticipantState() when $default != null:
return $default(_that.userId,_that.bookingId,_that.isSubmitting);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ParticipantState extends ParticipantState {
  const _ParticipantState({this.userId, this.bookingId, this.isSubmitting = false}): super._();
  factory _ParticipantState.fromJson(Map<String, dynamic> json) => _$ParticipantStateFromJson(json);

@override final  String? userId;
@override final  String? bookingId;
@override@JsonKey() final  bool isSubmitting;

/// Create a copy of ParticipantState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipantStateCopyWith<_ParticipantState> get copyWith => __$ParticipantStateCopyWithImpl<_ParticipantState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParticipantStateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipantState&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,bookingId,isSubmitting);
}

@override
String toString() {
    return 'ParticipantState(userId: $userId, bookingId: $bookingId, isSubmitting: $isSubmitting)';
}


}

/// @nodoc
abstract mixin class _$ParticipantStateCopyWith<$Res> implements $ParticipantStateCopyWith<$Res> {
  factory _$ParticipantStateCopyWith(_ParticipantState value, $Res Function(_ParticipantState) _then) = __$ParticipantStateCopyWithImpl;
@override @useResult
$Res call({
 String? userId, String? bookingId, bool isSubmitting
});




}
/// @nodoc
class __$ParticipantStateCopyWithImpl<$Res>
    implements _$ParticipantStateCopyWith<$Res> {
  __$ParticipantStateCopyWithImpl(this._self, this._then);

  final _ParticipantState _self;
  final $Res Function(_ParticipantState) _then;

/// Create a copy of ParticipantState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? bookingId = freezed,Object? isSubmitting = null,}) {
  return _then(_ParticipantState(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String?,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
