import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/home_booking_selector.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';

BookingModel booking({
  required String id,
  required DateTime start,
  required DateTime end,
}) {
  return BookingModel(
    id: id,
    title: id,
    recurrenceState: RecurrenceState.none,
    host: 'Host',
    createdAt: DateTime(2026),
    timeRange: CustomDateTimeRange(start: start, end: end),
    userId: 'user',
    location: LocationData(address: 'Address'),
    description: 'Description',
  );
}

void main() {
  final now = DateTime(2026, 8, 18, 12);

  test('selects a live booking before an upcoming booking', () {
    final live = booking(
      id: 'live',
      start: now.subtract(const Duration(minutes: 30)),
      end: now.add(const Duration(minutes: 30)),
    );
    final upcoming = booking(
      id: 'upcoming',
      start: now.add(const Duration(hours: 1)),
      end: now.add(const Duration(hours: 2)),
    );

    expect(selectCurrentOrUpcomingBookings([upcoming, live], now), [live]);
    expect(isBookingLive(live, now), isTrue);
  });

  test('selects every live booking in start order', () {
    final startedFirst = booking(
      id: 'started-first',
      start: now.subtract(const Duration(hours: 1)),
      end: now.add(const Duration(minutes: 10)),
    );
    final startedSecond = booking(
      id: 'started-second',
      start: now.subtract(const Duration(minutes: 30)),
      end: now.add(const Duration(minutes: 30)),
    );
    final upcoming = booking(
      id: 'upcoming',
      start: now.add(const Duration(minutes: 5)),
      end: now.add(const Duration(hours: 1)),
    );

    expect(
      selectCurrentOrUpcomingBookings([
        upcoming,
        startedSecond,
        startedFirst,
      ], now),
      [startedFirst, startedSecond],
    );
  });

  test('selects upcoming bookings that share the next start time', () {
    final start = now.add(const Duration(minutes: 20));
    final first = booking(
      id: 'first',
      start: start,
      end: start.add(const Duration(hours: 1)),
    );
    final second = booking(
      id: 'second',
      start: start,
      end: start.add(const Duration(hours: 2)),
    );
    final later = booking(
      id: 'later',
      start: start.add(const Duration(minutes: 1)),
      end: start.add(const Duration(hours: 2)),
    );

    expect(
      selectCurrentOrUpcomingBookings([later, first, second], now),
      unorderedEquals([first, second]),
    );
  });

  test('selects the nearest upcoming booking and ignores past bookings', () {
    final past = booking(
      id: 'past',
      start: now.subtract(const Duration(hours: 2)),
      end: now.subtract(const Duration(hours: 1)),
    );
    final next = booking(
      id: 'next',
      start: now.add(const Duration(minutes: 20)),
      end: now.add(const Duration(hours: 1)),
    );
    final later = booking(
      id: 'later',
      start: now.add(const Duration(days: 1)),
      end: now.add(const Duration(days: 1, hours: 1)),
    );

    expect(selectCurrentOrUpcomingBookings([later, past, next], now), [next]);
    expect(isBookingLive(next, now), isFalse);
  });

  test('returns nothing when there are no live or future bookings', () {
    final endedNow = booking(
      id: 'ended',
      start: now.subtract(const Duration(hours: 1)),
      end: now,
    );

    expect(selectCurrentOrUpcomingBookings([endedNow], now), isEmpty);
  });
}
