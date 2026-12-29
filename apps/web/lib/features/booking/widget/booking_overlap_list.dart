import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:models/models.dart';
import 'package:website/features/booking/provider/booking_overlap_provider.dart';
import 'package:website/features/booking/widget/booking_overlap_time.dart';

/// Lists the bookings that share time with [booking], or nothing without any.
class BookingOverlapList extends ConsumerWidget {
  const BookingOverlapList({
    super.key,
    required this.booking,
    required this.onOpen,
  });

  final BookingModel booking;
  final ValueChanged<BookingModel> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overlapsWatcher = ref.watch(
      bookingOverlapsProvider.select((overlaps) => overlaps[booking.id]),
    );
    if (overlapsWatcher == null) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Also at this time',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final overlap in overlapsWatcher)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Material(
                type: MaterialType.transparency,
                child: ListTile(
                  onTap: () => onOpen(overlap),
                  contentPadding: const EdgeInsets.only(left: 16, right: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: colorScheme.outlineVariant),
                  ),
                  title: Text(overlap.title),
                  subtitle: Text(
                    '${overlap.host}, '
                    '${formatOverlapTime(overlap.timeRange, day: booking.timeRange.start)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
