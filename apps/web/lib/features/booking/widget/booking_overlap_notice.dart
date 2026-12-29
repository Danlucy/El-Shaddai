import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:models/models.dart';
import 'package:website/features/booking/controller/booking_controller.dart';
import 'package:website/features/booking/provider/booking_overlap_provider.dart';
import 'package:website/features/booking/widget/booking_overlap_time.dart';

/// Tells the host, while they pick a time, which saved bookings share it.
///
/// This is a hint from the bookings already in the browser. `submitBooking`
/// still decides whether the booking is accepted.
class BookingOverlapNotice extends ConsumerWidget {
  const BookingOverlapNotice({super.key});

  static const _warningBackground = Color(0xFF5A3A12);
  static const _warningForeground = Color(0xFFFFDCAE);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overlapsWatcher = ref.watch(bookingFormOverlapsProvider);
    final formWatcher = ref.watch(
      bookingControllerProvider.select(
        (booking) =>
            (allowsClash: booking.allowsClash, day: booking.timeRange?.start),
      ),
    );
    final day = formWatcher.day;
    if (overlapsWatcher.isEmpty || day == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final blocking = overlapsWatcher
        .where((booking) => !booking.allowsClash)
        .toList();

    final (icon, background, foreground, message) = switch (blocking) {
      [_, ...] => (
        Icons.block,
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        '${_describe(blocking, day)} '
            '${blocking.length == 1 ? "doesn't" : "don't"} allow overlap. '
            'Choose another time.',
      ),
      _ when !formWatcher.allowsClash => (
        Icons.error_outline,
        _warningBackground,
        _warningForeground,
        'Overlaps ${_describe(overlapsWatcher, day)}. '
            'Turn on Allow overlap prayers to book this time.',
      ),
      _ => (
        Icons.layers_outlined,
        colorScheme.tertiaryContainer,
        colorScheme.onTertiaryContainer,
        'Shares this time with ${_describe(overlapsWatcher, day)}.',
      ),
    };

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: foreground),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message, style: TextStyle(color: foreground)),
            ),
          ],
        ),
      ),
    );
  }

  String _describe(List<BookingModel> bookings, DateTime day) {
    final first = bookings.first;
    final others = bookings.length - 1;
    final time = formatOverlapTime(first.timeRange, day: day);

    return '${first.title} ($time)${others > 0 ? ' and $others more' : ''}';
  }
}
