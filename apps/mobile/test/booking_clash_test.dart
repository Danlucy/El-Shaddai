import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/booking/controller/booking_controller.dart';
import 'package:mobile/features/booking/widgets/booking_clash_checkbox.dart';
import 'package:mobile/features/booking/widgets/clashing_badge.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';

BookingModel _booking({bool allowsClash = false}) {
  return BookingModel(
    id: 'booking-1',
    title: 'Prayer Watch',
    recurrenceState: RecurrenceState.none,
    host: 'Host',
    createdAt: DateTime(2026),
    timeRange: CustomDateTimeRange(
      start: DateTime(2026, 11, 16, 9),
      end: DateTime(2026, 11, 16, 10),
    ),
    userId: 'user-1',
    location: LocationData(address: 'Main hall'),
    description: 'Description',
    allowsClash: allowsClash,
  );
}

Widget _app(Widget child, {ProviderContainer? container}) {
  final app = MaterialApp(
    theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
    home: Scaffold(body: child),
  );
  if (container == null) return app;
  return UncontrolledProviderScope(container: container, child: app);
}

void main() {
  test('treats a saved booking without the field as non-clashing', () {
    final json = _booking(allowsClash: true).toJson()..remove('allowsClash');

    expect(BookingModel.fromJson(json).allowsClash, isFalse);
  });

  group('booking form', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(bookingControllerProvider, (_, _) {});
    });

    test('starts non-clashing and clears back to non-clashing', () {
      final bookingFunction = container.read(
        bookingControllerProvider.notifier,
      );
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.setAllowsClash(true);
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.clearState();
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);
    });

    test('keeps the choice when loading, copying and clearing the map pin', () {
      final bookingFunction = container.read(
        bookingControllerProvider.notifier,
      );

      bookingFunction.setState(_booking(allowsClash: true));
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.setChords(null);
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.copyState(_booking(allowsClash: true));
      final copied = container.read(bookingControllerProvider);
      expect(copied.allowsClash, isTrue);
      expect(copied.bookingId, isNull);
    });

    testWidgets('checkbox toggles the choice', (tester) async {
      await tester.pumpWidget(
        _app(const BookingClashCheckbox(), container: container),
      );

      await tester.tap(find.text('Allow clashing'));
      await tester.pump();
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      await tester.tap(find.text('Allow clashing'));
      await tester.pump();
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);
    });
  });

  testWidgets('badge shows a label, or an icon with the same meaning', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ClashingBadge()));
    expect(find.text('Clashing'), findsOneWidget);

    await tester.pumpWidget(_app(const ClashingBadge(iconOnly: true)));
    expect(find.text('Clashing'), findsNothing);
    expect(find.bySemanticsLabel('Clashing'), findsOneWidget);
  });
}
