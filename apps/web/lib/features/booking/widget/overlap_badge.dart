import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:website/features/booking/provider/booking_overlap_provider.dart';

/// Shows how many bookings share time with this one, or nothing without any.
class OverlapBadge extends ConsumerWidget {
  const OverlapBadge({
    super.key,
    required this.bookingId,
    this.padding = EdgeInsets.zero,
  });

  final String bookingId;

  /// Space around the label, left out when there is nothing to show.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overlapCountWatcher = ref.watch(
      bookingOverlapsProvider.select(
        (overlaps) => overlaps[bookingId]?.length ?? 0,
      ),
    );
    if (overlapCountWatcher == 0) return const SizedBox.shrink();

    final color = context.colors.tertiary;

    return Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.layers_outlined, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            overlapCountWatcher == 1
                ? '1 overlap'
                : '$overlapCountWatcher overlaps',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
