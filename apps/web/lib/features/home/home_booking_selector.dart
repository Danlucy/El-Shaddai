import 'package:models/models.dart';

/// Returns every live booking, or the next one when nothing is live.
///
/// Clashing bookings can share a time, so several may be live together or be
/// next with the same start time.
List<BookingModel> selectCurrentOrUpcomingBookings(
  Iterable<BookingModel> bookings,
  DateTime now,
) {
  final visibleBookings =
      bookings.where((booking) => booking.timeRange.end.isAfter(now)).toList()
        ..sort(
          (first, second) =>
              first.timeRange.start.compareTo(second.timeRange.start),
        );
  if (visibleBookings.isEmpty) return const [];

  final liveBookings = visibleBookings
      .where((booking) => isBookingLive(booking, now))
      .toList();
  if (liveBookings.isNotEmpty) return liveBookings;

  final nextStart = visibleBookings.first.timeRange.start;
  return visibleBookings
      .where((booking) => booking.timeRange.start.isAtSameMomentAs(nextStart))
      .toList();
}

bool isBookingLive(BookingModel booking, DateTime now) {
  return !booking.timeRange.start.isAfter(now) &&
      booking.timeRange.end.isAfter(now);
}
