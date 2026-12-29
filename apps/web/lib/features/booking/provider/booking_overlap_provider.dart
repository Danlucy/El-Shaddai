import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:website/features/booking/controller/booking_controller.dart';
import 'package:website/features/booking/provider/booking_provider.dart';

part 'booking_overlap_provider.g.dart';

/// The bookings that share time with each booking, keyed by booking ID.
///
/// Reads every booking rather than the searched list, so a search cannot hide
/// an overlap.
@riverpod
Map<String, List<BookingModel>> bookingOverlaps(Ref ref) {
  final bookingsWatcher = ref.watch(getCurrentOrgBookingsStreamProvider).value;
  if (bookingsWatcher == null) return const {};

  return findBookingOverlaps(bookingsWatcher);
}

/// The saved bookings that share time with the booking being created or edited.
@riverpod
List<BookingModel> bookingFormOverlaps(Ref ref) {
  final formWatcher = ref.watch(
    bookingControllerProvider.select(
      (booking) => (
        bookingId: booking.bookingId,
        timeRange: booking.timeRange,
        recurrenceState: booking.recurrenceState,
        recurrenceFrequency: booking.recurrenceFrequency,
      ),
    ),
  );
  final bookingsWatcher = ref.watch(getCurrentOrgBookingsStreamProvider).value;

  final timeRange = formWatcher.timeRange;
  if (bookingsWatcher == null ||
      timeRange == null ||
      !timeRange.end.isAfter(timeRange.start)) {
    return const [];
  }

  return findBookingsOverlappingRanges(
    ranges: expandBookingOccurrences(
      timeRange: timeRange,
      // Editing changes one saved booking, never the whole series.
      recurrenceState: formWatcher.bookingId == null
          ? formWatcher.recurrenceState
          : RecurrenceState.none,
      recurrenceFrequency: formWatcher.recurrenceFrequency,
    ),
    bookings: bookingsWatcher.where(
      (booking) => booking.id != formWatcher.bookingId,
    ),
  );
}
