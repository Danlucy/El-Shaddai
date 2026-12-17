// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participation_event_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParticipationEventModel _$ParticipationEventModelFromJson(
  Map<String, dynamic> json,
) => _ParticipationEventModel(
  id: json['id'] as String,
  userId: json['userId'] as String,
  userName: json['userName'] as String,
  bookingId: json['bookingId'] as String,
  action: $enumDecode(_$ParticipationActionEnumMap, json['action']),
  occurredAt: const TimestampConverter().fromJson(json['occurredAt'] as Object),
  booking: BookingHistorySnapshotModel.fromJson(
    json['booking'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$ParticipationEventModelToJson(
  _ParticipationEventModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'userId': instance.userId,
  'userName': instance.userName,
  'bookingId': instance.bookingId,
  'action': _$ParticipationActionEnumMap[instance.action]!,
  'occurredAt': const TimestampConverter().toJson(instance.occurredAt),
  'booking': instance.booking.toJson(),
};

const _$ParticipationActionEnumMap = {
  ParticipationAction.joined: 'joined',
  ParticipationAction.left: 'left',
};
