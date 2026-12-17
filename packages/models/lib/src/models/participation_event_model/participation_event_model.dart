// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:util/util.dart';
import '../booking_history_snapshot_model/booking_history_snapshot_model.dart';

part 'participation_event_model.freezed.dart';
part 'participation_event_model.g.dart';

enum ParticipationAction { joined, left }

@freezed
sealed class ParticipationEventModel with _$ParticipationEventModel {
  @JsonSerializable(explicitToJson: true)
  const factory ParticipationEventModel({
    required String id,
    required String userId,
    required String userName,
    required String bookingId,
    required ParticipationAction action,
    @TimestampConverter() required DateTime occurredAt,
    required BookingHistorySnapshotModel booking,
  }) = _ParticipationEventModel;

  factory ParticipationEventModel.fromJson(Map<String, dynamic> json) =>
      _$ParticipationEventModelFromJson(json);
}
