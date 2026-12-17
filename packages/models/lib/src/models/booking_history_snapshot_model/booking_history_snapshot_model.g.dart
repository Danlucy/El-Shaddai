// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_history_snapshot_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookingHistorySnapshotModel _$BookingHistorySnapshotModelFromJson(
  Map<String, dynamic> json,
) => _BookingHistorySnapshotModel(
  title: json['title'] as String,
  host: json['host'] as String,
  venue: json['venue'] as String,
  startsAt: _$JsonConverterFromJson<Object, DateTime>(
    json['startsAt'],
    const TimestampConverter().fromJson,
  ),
  endsAt: _$JsonConverterFromJson<Object, DateTime>(
    json['endsAt'],
    const TimestampConverter().fromJson,
  ),
);

Map<String, dynamic> _$BookingHistorySnapshotModelToJson(
  _BookingHistorySnapshotModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'host': instance.host,
  'venue': instance.venue,
  'startsAt': _$JsonConverterToJson<Object, DateTime>(
    instance.startsAt,
    const TimestampConverter().toJson,
  ),
  'endsAt': _$JsonConverterToJson<Object, DateTime>(
    instance.endsAt,
    const TimestampConverter().toJson,
  ),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
