import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:website/features/booking/controller/booking_controller.dart';

/// Lets the host choose whether the booking may share its time.
class BookingOverlapSwitch extends ConsumerWidget {
  const BookingOverlapSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowsClashWatcher = ref.watch(
      bookingControllerProvider.select((booking) => booking.allowsClash),
    );
    final bookingFunction = ref.read(bookingControllerProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        value: allowsClashWatcher,
        onChanged: bookingFunction.setAllowsClash,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.only(left: 16, right: 12),
        // Matches the outline of BookingTextField so the row reads as a field.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: colorScheme.outline),
        ),
        secondary: Icon(Icons.layers_outlined, color: colorScheme.secondary),
        title: Text(
          'Allow overlap prayers',
          style: TextStyle(color: colorScheme.secondary),
        ),
        subtitle: const Text('Only with others that also allow it.'),
      ),
    );
  }
}
