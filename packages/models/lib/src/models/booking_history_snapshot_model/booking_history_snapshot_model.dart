// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:util/util.dart';

part 'booking_history_snapshot_model.freezed.dart';
part 'booking_history_snapshot_model.g.dart';

@freezed
sealed class BookingHistorySnapshotModel with _$BookingHistorySnapshotModel {
  @JsonSerializable(explicitToJson: true)
  const factory BookingHistorySnapshotModel({
    required String title,
    required String host,
    required String venue,
    @TimestampConverter() DateTime? startsAt,
    @TimestampConverter() DateTime? endsAt,
  }) = _BookingHistorySnapshotModel;

  factory BookingHistorySnapshotModel.fromJson(Map<String, dynamic> json) =>
      _$BookingHistorySnapshotModelFromJson(json);
}
