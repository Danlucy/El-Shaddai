// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:util/util.dart';
import '../booking_history_snapshot_model/booking_history_snapshot_model.dart';

part 'participation_summary_model.freezed.dart';
part 'participation_summary_model.g.dart';

@freezed
sealed class ParticipationSummaryModel with _$ParticipationSummaryModel {
  @JsonSerializable(explicitToJson: true)
  const factory ParticipationSummaryModel({
    required String id,
    required String userId,
    required String bookingId,
    required bool joined,
    @TimestampConverter() required DateTime lastActivityAt,
    @TimestampConverter() DateTime? firstRecordedJoinAt,
    required BookingHistorySnapshotModel booking,
  }) = _ParticipationSummaryModel;

  factory ParticipationSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$ParticipationSummaryModelFromJson(json);
}
