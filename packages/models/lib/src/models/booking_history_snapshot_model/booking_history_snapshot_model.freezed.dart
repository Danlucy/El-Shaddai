// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_history_snapshot_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingHistorySnapshotModel {

 String get title; String get host; String get venue;@TimestampConverter() DateTime? get startsAt;@TimestampConverter() DateTime? get endsAt;
/// Create a copy of BookingHistorySnapshotModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingHistorySnapshotModelCopyWith<BookingHistorySnapshotModel> get copyWith => _$BookingHistorySnapshotModelCopyWithImpl<BookingHistorySnapshotModel>(this as BookingHistorySnapshotModel, _$identity);

  /// Serializes this BookingHistorySnapshotModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookingHistorySnapshotModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingHistorySnapshotModel&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.venue, _this.venue) || other.venue == _this.venue)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookingHistorySnapshotModel;
  return Object.hash(runtimeType,_this.title,_this.host,_this.venue,_this.startsAt,_this.endsAt);
}

@override
String toString() {
  final _this = this as BookingHistorySnapshotModel;
  return 'BookingHistorySnapshotModel(title: ${_this.title}, host: ${_this.host}, venue: ${_this.venue}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt})';
}


}

/// @nodoc
abstract mixin class $BookingHistorySnapshotModelCopyWith<$Res>  {
  factory $BookingHistorySnapshotModelCopyWith(BookingHistorySnapshotModel value, $Res Function(BookingHistorySnapshotModel) _then) = _$BookingHistorySnapshotModelCopyWithImpl;
@useResult
$Res call({
 String title, String host, String venue,@TimestampConverter() DateTime? startsAt,@TimestampConverter() DateTime? endsAt
});




}
/// @nodoc
class _$BookingHistorySnapshotModelCopyWithImpl<$Res>
    implements $BookingHistorySnapshotModelCopyWith<$Res> {
  _$BookingHistorySnapshotModelCopyWithImpl(this._self, this._then);

  final BookingHistorySnapshotModel _self;
  final $Res Function(BookingHistorySnapshotModel) _then;

/// Create a copy of BookingHistorySnapshotModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? host = null,Object? venue = null,Object? startsAt = freezed,Object? endsAt = freezed,}) {
  return _then(BookingHistorySnapshotModel(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,venue: null == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingHistorySnapshotModel].
extension BookingHistorySnapshotModelPatterns on BookingHistorySnapshotModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingHistorySnapshotModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingHistorySnapshotModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingHistorySnapshotModel value)  $default,){
final _that = this;
switch (_that) {
case _BookingHistorySnapshotModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingHistorySnapshotModel value)?  $default,){
final _that = this;
switch (_that) {
case _BookingHistorySnapshotModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String host,  String venue, @TimestampConverter()  DateTime? startsAt, @TimestampConverter()  DateTime? endsAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingHistorySnapshotModel() when $default != null:
return $default(_that.title,_that.host,_that.venue,_that.startsAt,_that.endsAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String host,  String venue, @TimestampConverter()  DateTime? startsAt, @TimestampConverter()  DateTime? endsAt)  $default,) {final _that = this;
switch (_that) {
case _BookingHistorySnapshotModel():
return $default(_that.title,_that.host,_that.venue,_that.startsAt,_that.endsAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String host,  String venue, @TimestampConverter()  DateTime? startsAt, @TimestampConverter()  DateTime? endsAt)?  $default,) {final _that = this;
switch (_that) {
case _BookingHistorySnapshotModel() when $default != null:
return $default(_that.title,_that.host,_that.venue,_that.startsAt,_that.endsAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _BookingHistorySnapshotModel implements BookingHistorySnapshotModel {
  const _BookingHistorySnapshotModel({required this.title, required this.host, required this.venue, @TimestampConverter() this.startsAt, @TimestampConverter() this.endsAt});
  factory _BookingHistorySnapshotModel.fromJson(Map<String, dynamic> json) => _$BookingHistorySnapshotModelFromJson(json);

@override final  String title;
@override final  String host;
@override final  String venue;
@override@TimestampConverter() final  DateTime? startsAt;
@override@TimestampConverter() final  DateTime? endsAt;

/// Create a copy of BookingHistorySnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingHistorySnapshotModelCopyWith<_BookingHistorySnapshotModel> get copyWith => __$BookingHistorySnapshotModelCopyWithImpl<_BookingHistorySnapshotModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingHistorySnapshotModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingHistorySnapshotModel&&(identical(other.title, title) || other.title == title)&&(identical(other.host, host) || other.host == host)&&(identical(other.venue, venue) || other.venue == venue)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,host,venue,startsAt,endsAt);
}

@override
String toString() {
    return 'BookingHistorySnapshotModel(title: $title, host: $host, venue: $venue, startsAt: $startsAt, endsAt: $endsAt)';
}


}

/// @nodoc
abstract mixin class _$BookingHistorySnapshotModelCopyWith<$Res> implements $BookingHistorySnapshotModelCopyWith<$Res> {
  factory _$BookingHistorySnapshotModelCopyWith(_BookingHistorySnapshotModel value, $Res Function(_BookingHistorySnapshotModel) _then) = __$BookingHistorySnapshotModelCopyWithImpl;
@override @useResult
$Res call({
 String title, String host, String venue,@TimestampConverter() DateTime? startsAt,@TimestampConverter() DateTime? endsAt
});




}
/// @nodoc
class __$BookingHistorySnapshotModelCopyWithImpl<$Res>
    implements _$BookingHistorySnapshotModelCopyWith<$Res> {
  __$BookingHistorySnapshotModelCopyWithImpl(this._self, this._then);

  final _BookingHistorySnapshotModel _self;
  final $Res Function(_BookingHistorySnapshotModel) _then;

/// Create a copy of BookingHistorySnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? host = null,Object? venue = null,Object? startsAt = freezed,Object? endsAt = freezed,}) {
  return _then(_BookingHistorySnapshotModel(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,venue: null == venue ? _self.venue : venue // ignore: cast_nullable_to_non_nullable
as String,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
