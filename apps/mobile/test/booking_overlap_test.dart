import 'package:flutter_test/flutter_test.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';

CustomDateTimeRange range(
  int startDay,
  int startHour,
  int endDay,
  int endHour,
) {
  return CustomDateTimeRange(
    start: DateTime(2026, 7, startDay, startHour),
    end: DateTime(2026, 7, endDay, endHour),
  );
}

BookingModel booking(String id, CustomDateTimeRange timeRange) {
  return BookingModel(
    id: id,
    title: id,
    recurrenceState: RecurrenceState.none,
    host: 'Host',
    createdAt: DateTime(2026),
    timeRange: timeRange,
    userId: 'user-1',
    location: LocationData(address: null),
    description: '',
    allowsClash: true,
  );
}

void main() {
  group('findBookingOverlaps', () {
    Map<String, List<String>> overlapIds(List<BookingModel> bookings) {
      return findBookingOverlaps(
        bookings,
      ).map((id, overlaps) => MapEntry(id, [for (final b in overlaps) b.id]));
    }

    test('ignores bookings that may overlap but do not', () {
      expect(
        overlapIds([
          booking('morning', range(3, 9, 3, 10)),
          booking('back-to-back', range(3, 10, 3, 11)),
          booking('next day', range(4, 9, 4, 10)),
        ]),
        isEmpty,
      );
    });

    test('lists an overlap on both bookings, whatever their order', () {
      expect(
        overlapIds([
          booking('second', range(3, 10, 3, 12)),
          booking('first', range(3, 9, 3, 11)),
        ]),
        {
          'first': ['second'],
          'second': ['first'],
        },
      );
    });

    test('finds later overlaps past a short booking', () {
      expect(
        overlapIds([
          booking('all day', range(3, 0, 4, 0)),
          booking('short', range(3, 1, 3, 2)),
          booking('evening', range(3, 19, 3, 20)),
        ]),
        {
          'all day': ['short', 'evening'],
          'short': ['all day'],
          'evening': ['all day'],
        },
      );
    });

    test('finds bookings with the same time and across midnight', () {
      expect(
        overlapIds([
          booking('overnight', range(3, 22, 4, 6)),
          booking('dawn A', range(4, 5, 4, 7)),
          booking('dawn B', range(4, 5, 4, 7)),
        ]),
        {
          'overnight': ['dawn A', 'dawn B'],
          'dawn A': ['overnight', 'dawn B'],
          'dawn B': ['overnight', 'dawn A'],
        },
      );
    });
  });

  test('findBookingsOverlappingRanges returns each match, earliest first', () {
    final overlaps = findBookingsOverlappingRanges(
      ranges: [range(3, 9, 3, 11), range(4, 9, 4, 11)],
      bookings: [
        booking('later', range(4, 10, 4, 12)),
        booking('both', range(3, 10, 4, 10)),
        booking('free', range(3, 7, 3, 9)),
      ],
    );

    expect(overlaps.map((b) => b.id), ['both', 'later']);
  });

  group('expandBookingOccurrences', () {
    List<int> startDays(RecurrenceState recurrenceState) => [
      for (final occurrence in expandBookingOccurrences(
        timeRange: range(1, 9, 1, 10),
        recurrenceState: recurrenceState,
        recurrenceFrequency: 3,
      ))
        occurrence.start.day,
    ];

    test('repeats by day or week, and only when recurring', () {
      expect(startDays(RecurrenceState.none), [1]);
      expect(startDays(RecurrenceState.daily), [1, 2, 3]);
      expect(startDays(RecurrenceState.weekly), [1, 8, 15]);
    });
  });

  group('findOverlappingDates', () {
    test('does not treat back-to-back bookings as overlapping', () {
      final dates = findOverlappingDates(
        candidateRanges: [range(3, 10, 3, 11)],
        existingRanges: [range(3, 9, 3, 10)],
      );

      expect(dates, isEmpty);
    });

    test('returns sorted unique calendar dates of the actual overlap', () {
      final dates = findOverlappingDates(
        candidateRanges: [range(5, 9, 5, 10), range(3, 9, 5, 10)],
        existingRanges: [range(4, 0, 6, 0), range(5, 9, 5, 11)],
      );

      expect(dates, [DateTime(2026, 7, 4), DateTime(2026, 7, 5)]);
    });
  });

  group('formatOverlappingDates', () {
    test('lists three dates without a suffix when there are only three', () {
      final message = formatOverlappingDates([
        DateTime(2026, 7, 5),
        DateTime(2026, 7, 3),
        DateTime(2026, 7, 4),
      ]);

      expect(message, '[3/7/26], [4/7/26], [5/7/26]');
    });

    test('lists the first three dates followed by and more', () {
      final message = formatOverlappingDates([
        DateTime(2026, 7, 6),
        DateTime(2026, 7, 3),
        DateTime(2026, 7, 5),
        DateTime(2026, 7, 4),
      ]);

      expect(message, '[3/7/26], [4/7/26], [5/7/26] and more');
    });
  });
}
