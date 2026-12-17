// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'participation_summary_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParticipationSummaryModel {

 String get id; String get userId; String get bookingId; bool get joined;@TimestampConverter() DateTime get lastActivityAt;@TimestampConverter() DateTime? get firstRecordedJoinAt; BookingHistorySnapshotModel get booking;
/// Create a copy of ParticipationSummaryModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipationSummaryModelCopyWith<ParticipationSummaryModel> get copyWith => _$ParticipationSummaryModelCopyWithImpl<ParticipationSummaryModel>(this as ParticipationSummaryModel, _$identity);

  /// Serializes this ParticipationSummaryModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ParticipationSummaryModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipationSummaryModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.bookingId, _this.bookingId) || other.bookingId == _this.bookingId)&&(identical(other.joined, _this.joined) || other.joined == _this.joined)&&(identical(other.lastActivityAt, _this.lastActivityAt) || other.lastActivityAt == _this.lastActivityAt)&&(identical(other.firstRecordedJoinAt, _this.firstRecordedJoinAt) || other.firstRecordedJoinAt == _this.firstRecordedJoinAt)&&(identical(other.booking, _this.booking) || other.booking == _this.booking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ParticipationSummaryModel;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.bookingId,_this.joined,_this.lastActivityAt,_this.firstRecordedJoinAt,_this.booking);
}

@override
String toString() {
  final _this = this as ParticipationSummaryModel;
  return 'ParticipationSummaryModel(id: ${_this.id}, userId: ${_this.userId}, bookingId: ${_this.bookingId}, joined: ${_this.joined}, lastActivityAt: ${_this.lastActivityAt}, firstRecordedJoinAt: ${_this.firstRecordedJoinAt}, booking: ${_this.booking})';
}


}

/// @nodoc
abstract mixin class $ParticipationSummaryModelCopyWith<$Res>  {
  factory $ParticipationSummaryModelCopyWith(ParticipationSummaryModel value, $Res Function(ParticipationSummaryModel) _then) = _$ParticipationSummaryModelCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String bookingId, bool joined,@TimestampConverter() DateTime lastActivityAt,@TimestampConverter() DateTime? firstRecordedJoinAt, BookingHistorySnapshotModel booking
});


$BookingHistorySnapshotModelCopyWith<$Res> get booking;

}
/// @nodoc
class _$ParticipationSummaryModelCopyWithImpl<$Res>
    implements $ParticipationSummaryModelCopyWith<$Res> {
  _$ParticipationSummaryModelCopyWithImpl(this._self, this._then);

  final ParticipationSummaryModel _self;
  final $Res Function(ParticipationSummaryModel) _then;

/// Create a copy of ParticipationSummaryModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? bookingId = null,Object? joined = null,Object? lastActivityAt = null,Object? firstRecordedJoinAt = freezed,Object? booking = null,}) {
  return _then(ParticipationSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,lastActivityAt: null == lastActivityAt ? _self.lastActivityAt : lastActivityAt // ignore: cast_nullable_to_non_nullable
as DateTime,firstRecordedJoinAt: freezed == firstRecordedJoinAt ? _self.firstRecordedJoinAt : firstRecordedJoinAt // ignore: cast_nullable_to_non_nullable
as DateTime?,booking: null == booking ? _self.booking : booking // ignore: cast_nullable_to_non_nullable
as BookingHistorySnapshotModel,
  ));
}
/// Create a copy of ParticipationSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookingHistorySnapshotModelCopyWith<$Res> get booking {
  
  return $BookingHistorySnapshotModelCopyWith<$Res>(_self.booking, (value) {
    return _then(_self.copyWith(booking: value));
  });
}
}


/// Adds pattern-matching-related methods to [ParticipationSummaryModel].
extension ParticipationSummaryModelPatterns on ParticipationSummaryModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParticipationSummaryModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParticipationSummaryModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParticipationSummaryModel value)  $default,){
final _that = this;
switch (_that) {
case _ParticipationSummaryModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParticipationSummaryModel value)?  $default,){
final _that = this;
switch (_that) {
case _ParticipationSummaryModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String bookingId,  bool joined, @TimestampConverter()  DateTime lastActivityAt, @TimestampConverter()  DateTime? firstRecordedJoinAt,  BookingHistorySnapshotModel booking)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParticipationSummaryModel() when $default != null:
return $default(_that.id,_that.userId,_that.bookingId,_that.joined,_that.lastActivityAt,_that.firstRecordedJoinAt,_that.booking);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String bookingId,  bool joined, @TimestampConverter()  DateTime lastActivityAt, @TimestampConverter()  DateTime? firstRecordedJoinAt,  BookingHistorySnapshotModel booking)  $default,) {final _that = this;
switch (_that) {
case _ParticipationSummaryModel():
return $default(_that.id,_that.userId,_that.bookingId,_that.joined,_that.lastActivityAt,_that.firstRecordedJoinAt,_that.booking);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String bookingId,  bool joined, @TimestampConverter()  DateTime lastActivityAt, @TimestampConverter()  DateTime? firstRecordedJoinAt,  BookingHistorySnapshotModel booking)?  $default,) {final _that = this;
switch (_that) {
case _ParticipationSummaryModel() when $default != null:
return $default(_that.id,_that.userId,_that.bookingId,_that.joined,_that.lastActivityAt,_that.firstRecordedJoinAt,_that.booking);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ParticipationSummaryModel implements ParticipationSummaryModel {
  const _ParticipationSummaryModel({required this.id, required this.userId, required this.bookingId, required this.joined, @TimestampConverter() required this.lastActivityAt, @TimestampConverter() this.firstRecordedJoinAt, required this.booking});
  factory _ParticipationSummaryModel.fromJson(Map<String, dynamic> json) => _$ParticipationSummaryModelFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String bookingId;
@override final  bool joined;
@override@TimestampConverter() final  DateTime lastActivityAt;
@override@TimestampConverter() final  DateTime? firstRecordedJoinAt;
@override final  BookingHistorySnapshotModel booking;

/// Create a copy of ParticipationSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipationSummaryModelCopyWith<_ParticipationSummaryModel> get copyWith => __$ParticipationSummaryModelCopyWithImpl<_ParticipationSummaryModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParticipationSummaryModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipationSummaryModel&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.lastActivityAt, lastActivityAt) || other.lastActivityAt == lastActivityAt)&&(identical(other.firstRecordedJoinAt, firstRecordedJoinAt) || other.firstRecordedJoinAt == firstRecordedJoinAt)&&(identical(other.booking, booking) || other.booking == booking));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,bookingId,joined,lastActivityAt,firstRecordedJoinAt,booking);
}

@override
String toString() {
    return 'ParticipationSummaryModel(id: $id, userId: $userId, bookingId: $bookingId, joined: $joined, lastActivityAt: $lastActivityAt, firstRecordedJoinAt: $firstRecordedJoinAt, booking: $booking)';
}


}

/// @nodoc
abstract mixin class _$ParticipationSummaryModelCopyWith<$Res> implements $ParticipationSummaryModelCopyWith<$Res> {
  factory _$ParticipationSummaryModelCopyWith(_ParticipationSummaryModel value, $Res Function(_ParticipationSummaryModel) _then) = __$ParticipationSummaryModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String bookingId, bool joined,@TimestampConverter() DateTime lastActivityAt,@TimestampConverter() DateTime? firstRecordedJoinAt, BookingHistorySnapshotModel booking
});


@override $BookingHistorySnapshotModelCopyWith<$Res> get booking;

}
/// @nodoc
class __$ParticipationSummaryModelCopyWithImpl<$Res>
    implements _$ParticipationSummaryModelCopyWith<$Res> {
  __$ParticipationSummaryModelCopyWithImpl(this._self, this._then);

  final _ParticipationSummaryModel _self;
  final $Res Function(_ParticipationSummaryModel) _then;

/// Create a copy of ParticipationSummaryModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? bookingId = null,Object? joined = null,Object? lastActivityAt = null,Object? firstRecordedJoinAt = freezed,Object? booking = null,}) {
  return _then(_ParticipationSummaryModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as String,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,lastActivityAt: null == lastActivityAt ? _self.lastActivityAt : lastActivityAt // ignore: cast_nullable_to_non_nullable
as DateTime,firstRecordedJoinAt: freezed == firstRecordedJoinAt ? _self.firstRecordedJoinAt : firstRecordedJoinAt // ignore: cast_nullable_to_non_nullable
as DateTime?,booking: null == booking ? _self.booking : booking // ignore: cast_nullable_to_non_nullable
as BookingHistorySnapshotModel,
  ));
}

/// Create a copy of ParticipationSummaryModel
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
