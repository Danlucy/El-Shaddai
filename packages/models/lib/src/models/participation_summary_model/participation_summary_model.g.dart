// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participation_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParticipationSummaryModel _$ParticipationSummaryModelFromJson(
  Map<String, dynamic> json,
) => _ParticipationSummaryModel(
  id: json['id'] as String,
  userId: json['userId'] as String,
  bookingId: json['bookingId'] as String,
  joined: json['joined'] as bool,
  lastActivityAt: const TimestampConverter().fromJson(
    json['lastActivityAt'] as Object,
  ),
  firstRecordedJoinAt: _$JsonConverterFromJson<Object, DateTime>(
    json['firstRecordedJoinAt'],
    const TimestampConverter().fromJson,
  ),
  booking: BookingHistorySnapshotModel.fromJson(
    json['booking'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$ParticipationSummaryModelToJson(
  _ParticipationSummaryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'bookingId': instance.bookingId,
  'joined': instance.joined,
  'lastActivityAt': const TimestampConverter().toJson(instance.lastActivityAt),
  'firstRecordedJoinAt': _$JsonConverterToJson<Object, DateTime>(
    instance.firstRecordedJoinAt,
    const TimestampConverter().toJson,
  ),
  'booking': instance.booking.toJson(),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
