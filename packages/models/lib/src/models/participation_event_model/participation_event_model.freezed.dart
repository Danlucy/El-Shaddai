// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participation_event_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipationEventModel {

 String get id; String get userId; String get userName; String get bookingId; ParticipationAction get action;@TimestampConverter() DateTime get occurredAt; BookingHistorySnapshotModel get booking;
/// Create a copy of ParticipationEventModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipationEventModelCopyWith<ParticipationEventModel> get copyWith => _$ParticipationEventModelCopyWithImpl<ParticipationEventModel>(this as ParticipationEventModel, _$identity);

  /// Serializes this ParticipationEventModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParticipationEventModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationEventModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.userName, _this.userName) || other.userName == _this.userName)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.occurredAt, _this.occurredAt) || other.occurredAt == _this.occurredAt)&&(identical(other.booking, _this.booking) || other.booking == _this.booking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParticipationEventModel;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.userName,_this.bookingId,_this.action,_this.occurredAt,_this.booking);
}

@override
String toString() {
  final _this = this as ParticipationEventModel;
  return 'ParticipationEventModel(id: ${_this.id}, userId: ${_this.userId}, userName: ${_this.userName}, bookingId: ${_this.bookingId}, action: ${_this.action}, occurredAt: ${_this.occurredAt}, booking: ${_this.booking})';
}


}

/// @nodoc
abstract mixin class $ParticipationEventModelCopyWith<$Res>  {
  factory $ParticipationEventModelCopyWith(ParticipationEventModel value, $Res Function(ParticipationEventModel) _then) = _$ParticipationEventModelCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String userName, String bookingId, ParticipationAction action,@TimestampConverter() DateTime occurredAt, BookingHistorySnapshotModel booking
});


$BookingHistorySnapshotModelCopyWith<$Res> get booking;

}
/// @nodoc
class _$ParticipationEventModelCopyWithImpl<$Res>
    implements $ParticipationEventModelCopyWith<$Res> {
  _$ParticipationEventModelCopyWithImpl(this._self, this._then);

  final ParticipationEventModel _self;
  final $Res Function(ParticipationEventModel) _then;

/// Create a copy of ParticipationEventModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? userName = null,Object? bookingId = null,Object? action = null,Object? occurredAt = null,Object? booking = null,}) {
  return _then(ParticipationEventModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ParticipationAction,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,booking: null == booking ? _self.booking : booking // ignore: cast_nullable_to_non_nullable
as BookingHistorySnapshotModel,
  ));
}
/// Create a copy of ParticipationEventModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingHistorySnapshotModelCopyWith<$Res> get booking {
  
  return $BookingHistorySnapshotModelCopyWith<$Res>(_self.booking, (value) {
    return _then(_self.copyWith(booking: value));
  });
}
}


/// Adds pattern-matching-related methods to [ParticipationEventModel].
extension ParticipationEventModelPatterns on ParticipationEventModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParticipationEventModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParticipationEventModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParticipationEventModel value)  $default,){
final _that = this;
switch (_that) {
case _ParticipationEventModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParticipationEventModel value)?  $default,){
final _that = this;
switch (_that) {
case _ParticipationEventModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String userName,  String bookingId,  ParticipationAction action, @TimestampConverter()  DateTime occurredAt,  BookingHistorySnapshotModel booking)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParticipationEventModel() when $default != null:
return $default(_that.id,_that.userId,_that.userName,_that.bookingId,_that.action,_that.occurredAt,_that.booking);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String userName,  String bookingId,  ParticipationAction action, @TimestampConverter()  DateTime occurredAt,  BookingHistorySnapshotModel booking)  $default,) {final _that = this;
switch (_that) {
case _ParticipationEventModel():
return $default(_that.id,_that.userId,_that.userName,_that.bookingId,_that.action,_that.occurredAt,_that.booking);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String userName,  String bookingId,  ParticipationAction action, @TimestampConverter()  DateTime occurredAt,  BookingHistorySnapshotModel booking)?  $default,) {final _that = this;
switch (_that) {
case _ParticipationEventModel() when $default != null:
return $default(_that.id,_that.userId,_that.userName,_that.bookingId,_that.action,_that.occurredAt,_that.booking);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ParticipationEventModel implements ParticipationEventModel {
  const _ParticipationEventModel({required this.id, required this.userId, required this.userName, required this.bookingId, required this.action, @TimestampConverter() required this.occurredAt, required this.booking});
  factory _ParticipationEventModel.fromJson(Map<String, dynamic> json) => _$ParticipationEventModelFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String userName;
@override final  String bookingId;
@override final  ParticipationAction action;
@override@TimestampConverter() final  DateTime occurredAt;
@override final  BookingHistorySnapshotModel booking;

/// Create a copy of ParticipationEventModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipationEventModelCopyWith<_ParticipationEventModel> get copyWith => __$ParticipationEventModelCopyWithImpl<_ParticipationEventModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParticipationEventModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipationEventModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.action, action) || other.action == action)&&(identical(other.occurredAt, occurredAt) || other.occurredAt == occurredAt)&&(identical(other.booking, booking) || other.booking == booking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,userName,bookingId,action,occurredAt,booking);
}

@override
String toString() {
    return 'ParticipationEventModel(id: $id, userId: $userId, userName: $userName, bookingId: $bookingId, action: $action, occurredAt: $occurredAt, booking: $booking)';
}


}

/// @nodoc
abstract mixin class _$ParticipationEventModelCopyWith<$Res> implements $ParticipationEventModelCopyWith<$Res> {
  factory _$ParticipationEventModelCopyWith(_ParticipationEventModel value, $Res Function(_ParticipationEventModel) _then) = __$ParticipationEventModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String userName, String bookingId, ParticipationAction action,@TimestampConverter() DateTime occurredAt, BookingHistorySnapshotModel booking
});


@override $BookingHistorySnapshotModelCopyWith<$Res> get booking;

}
/// @nodoc
class __$ParticipationEventModelCopyWithImpl<$Res>
    implements _$ParticipationEventModelCopyWith<$Res> {
  __$ParticipationEventModelCopyWithImpl(this._self, this._then);

  final _ParticipationEventModel _self;
  final $Res Function(_ParticipationEventModel) _then;

/// Create a copy of ParticipationEventModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? userName = null,Object? bookingId = null,Object? action = null,Object? occurredAt = null,Object? booking = null,}) {
  return _then(_ParticipationEventModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,userName: null == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ParticipationAction,occurredAt: null == occurredAt ? _self.occurredAt : occurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,booking: null == booking ? _self.booking : booking // ignore: cast_nullable_to_non_nullable
as BookingHistorySnapshotModel,
  ));
}

/// Create a copy of ParticipationEventModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingHistorySnapshotModelCopyWith<$Res> get booking {
  
  return $BookingHistorySnapshotModelCopyWith<$Res>(_self.booking, (value) {
    return _then(_self.copyWith(booking: value));
  });
}
}

// dart format on
