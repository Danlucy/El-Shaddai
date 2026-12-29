import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:util/util.dart';

part 'booking_state.freezed.dart';
part 'booking_state.g.dart';

@freezed
sealed class BookingState with _$BookingState {
  const BookingState._();
  @CustomDateTimeRangeConverter()
  @LocationDataConverter()
  const factory BookingState({
    CustomDateTimeRange? timeRange,
    String? bookingId,
    String? hostId,
    String? title,
    String? description,
    LocationData? location,
    String? password,
    String? occurrenceId,
    @Default(RecurrenceState.none) RecurrenceState recurrenceState,
    @Default(2) int recurrenceFrequency,
    @Default(false) bool allowsClash,
  }) = _BookingState;
  factory BookingState.fromJson(Map<String, dynamic> json) =>
      _$BookingStateFromJson(json);
}

enum BookingSubmissionStatus { idle, submitting, success, failure }

class BookingSubmissionState {
  const BookingSubmissionState({
    this.status = BookingSubmissionStatus.idle,
    this.request,
    this.message,
    this.bookingIds = const [],
  });

  final BookingSubmissionStatus status;
  final BookingDTO? request;
  final String? message;
  final List<String> bookingIds;
}
