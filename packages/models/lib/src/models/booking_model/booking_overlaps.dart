import 'package:models/src/models/booking_model/booking_model.dart';
import 'package:util/util.dart';

/// Returns the bookings that share time with each booking, keyed by booking ID.
///
/// A booking without an overlap has no entry. Only the times count here:
/// [BookingModel.allowsClash] says a booking may overlap, not that it does.
Map<String, List<BookingModel>> findBookingOverlaps(
  Iterable<BookingModel> bookings,
) {
  final sorted = _sortedByStart(bookings);
  final overlaps = <String, List<BookingModel>>{};

  for (var i = 0; i < sorted.length; i++) {
    final booking = sorted[i];
    for (var j = i + 1; j < sorted.length; j++) {
      final later = sorted[j];
      // Sorted by start, so every booking after this one starts too late too.
      if (!later.timeRange.start.isBefore(booking.timeRange.end)) break;

      overlaps.putIfAbsent(booking.id, () => []).add(later);
      overlaps.putIfAbsent(later.id, () => []).add(booking);
    }
  }

  return overlaps;
}

/// Returns the [bookings] that share time with any of [ranges], earliest first.
List<BookingModel> findBookingsOverlappingRanges({
  required Iterable<CustomDateTimeRange> ranges,
  required Iterable<BookingModel> bookings,
}) {
  return _sortedByStart(
    bookings.where(
      (booking) =>
          ranges.any((range) => doTimeRangesOverlap(range, booking.timeRange)),
    ),
  );
}

/// Returns the time range of every occurrence a booking request creates.
List<CustomDateTimeRange> expandBookingOccurrences({
  required CustomDateTimeRange timeRange,
  required RecurrenceState recurrenceState,
  required int recurrenceFrequency,
}) {
  final daysBetween = switch (recurrenceState) {
    RecurrenceState.none => 0,
    RecurrenceState.daily => 1,
    RecurrenceState.weekly => 7,
  };
  if (daysBetween == 0) return [timeRange];

  return [
    for (var i = 0; i < recurrenceFrequency; i++)
      CustomDateTimeRange(
        start: timeRange.start.add(Duration(days: i * daysBetween)),
        end: timeRange.end.add(Duration(days: i * daysBetween)),
      ),
  ];
}

List<BookingModel> _sortedByStart(Iterable<BookingModel> bookings) {
  return bookings.toList()..sort(
    (first, second) => first.timeRange.start.compareTo(second.timeRange.start),
  );
}
