// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParticipantState _$ParticipantStateFromJson(Map<String, dynamic> json) =>
    _ParticipantState(
      userId: json['userId'] as String?,
      bookingId: json['bookingId'] as String?,
      isSubmitting: json['isSubmitting'] as bool? ?? false,
    );

Map<String, dynamic> _$ParticipantStateToJson(_ParticipantState instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'bookingId': instance.bookingId,
      'isSubmitting': instance.isSubmitting,
    };
