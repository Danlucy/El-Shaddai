import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:website/features/booking/controller/booking_controller.dart';

/// Lets the host choose whether the booking may share its time.
class BookingClashCheckbox extends ConsumerWidget {
  const BookingClashCheckbox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowsClashWatcher = ref.watch(
      bookingControllerProvider.select((booking) => booking.allowsClash),
    );
    final bookingFunction = ref.read(bookingControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      type: MaterialType.transparency,
      child: CheckboxListTile(
        value: allowsClashWatcher,
        onChanged: (value) => bookingFunction.setAllowsClash(value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        title: Text(
          'Allow clashing',
          style: TextStyle(color: colorScheme.secondary, fontSize: 20),
        ),
        subtitle: const Text(
          'Can share its time with other clashing bookings only.',
        ),
      ),
    );
  }
}
