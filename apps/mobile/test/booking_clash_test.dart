import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/booking/controller/booking_controller.dart';
import 'package:mobile/features/booking/provider/booking_provider.dart';
import 'package:mobile/features/booking/widgets/booking_overlap_list.dart';
import 'package:mobile/features/booking/widgets/booking_overlap_notice.dart';
import 'package:mobile/features/booking/widgets/booking_overlap_switch.dart';
import 'package:mobile/features/booking/widgets/overlap_badge.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';

BookingModel _booking({
  String id = 'booking-1',
  String title = 'Prayer Watch',
  bool allowsClash = false,
  int day = 16,
  int startHour = 9,
  int endHour = 10,
}) {
  return BookingModel(
    id: id,
    title: title,
    recurrenceState: RecurrenceState.none,
    host: 'Host',
    createdAt: DateTime(2026),
    timeRange: CustomDateTimeRange(
      start: DateTime(2026, 11, day, startHour),
      end: DateTime(2026, 11, day, endHour),
    ),
    userId: 'user-1',
    location: LocationData(address: 'Main hall'),
    description: 'Description',
    allowsClash: allowsClash,
  );
}

Widget _app(Widget child, {required ProviderContainer container}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
      home: Scaffold(body: child),
    ),
  );
}

/// A container whose organization has [bookings], with the form kept alive.
ProviderContainer _containerWith(List<BookingModel> bookings) {
  final container = ProviderContainer(
    overrides: [
      getCurrentOrgBookingsStreamProvider.overrideWithValue(
        AsyncValue.data(bookings),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.listen(bookingControllerProvider, (_, _) {});
  return container;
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

    test('starts allowing overlap and clears back to allowing it', () {
      final bookingFunction = container.read(
        bookingControllerProvider.notifier,
      );
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.setAllowsClash(false);
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.clearState();
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);
    });

    test('keeps a saved non-clashing booking unticked', () {
      final bookingFunction = container.read(
        bookingControllerProvider.notifier,
      );

      bookingFunction.setState(_booking());
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.setChords(null);
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.copyState(_booking());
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

    testWidgets('switch toggles the choice', (tester) async {
      await tester.pumpWidget(
        _app(const BookingOverlapSwitch(), container: container),
      );

      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await tester.tap(find.text('Allow overlap prayers'));
      await tester.pump();
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

      await tester.tap(find.text('Allow overlap prayers'));
      await tester.pump();
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);
    });
  });

  group('overlap badge', () {
    Future<void> pumpBadge(WidgetTester tester, List<BookingModel> bookings) {
      return tester.pumpWidget(
        _app(
          const OverlapBadge(bookingId: 'booking-1'),
          container: _containerWith(bookings),
        ),
      );
    }

    testWidgets('stays hidden for a booking that only allows overlap', (
      tester,
    ) async {
      await pumpBadge(tester, [
        _booking(allowsClash: true),
        _booking(id: 'later', allowsClash: true, startHour: 10, endHour: 11),
      ]);

      expect(find.textContaining('overlap'), findsNothing);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('counts the bookings that share its time', (tester) async {
      await pumpBadge(tester, [_booking(), _booking(id: 'second')]);
      expect(find.text('1 overlap'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pumpBadge(tester, [
        _booking(),
        _booking(id: 'second'),
        _booking(id: 'third'),
      ]);
      expect(find.text('2 overlaps'), findsOneWidget);
    });
  });

  testWidgets('overlap list opens the other booking', (tester) async {
    final booking = _booking();
    final other = _booking(id: 'other', title: 'Youth Prayer', endHour: 11);
    BookingModel? opened;

    await tester.pumpWidget(
      _app(
        BookingOverlapList(
          booking: booking,
          onOpen: (overlap) => opened = overlap,
        ),
        container: _containerWith([booking, other]),
      ),
    );

    expect(find.text('Also at this time'), findsOneWidget);
    expect(find.text('Prayer Watch'), findsNothing);

    await tester.tap(find.text('Youth Prayer'));
    expect(opened, other);
  });

  group('overlap notice', () {
    /// Shows the notice for a new booking from 9 to 10 on 16 November.
    Future<ProviderContainer> pumpNotice(
      WidgetTester tester,
      List<BookingModel> saved, {
      bool allowsClash = true,
    }) async {
      final container = _containerWith(saved);
      container
          .read(bookingControllerProvider.notifier)
          .copyState(_booking(allowsClash: allowsClash));
      await tester.pumpWidget(
        _app(const BookingOverlapNotice(), container: container),
      );
      return container;
    }

    testWidgets('stays hidden while the time is free', (tester) async {
      await pumpNotice(tester, [
        _booking(id: 'later', startHour: 10, endHour: 11),
      ]);

      expect(find.byType(Text), findsNothing);
    });

    testWidgets('names the booking that shares the time', (tester) async {
      await pumpNotice(tester, [
        _booking(id: 'a', title: 'Youth Prayer', allowsClash: true),
        _booking(id: 'b', title: 'Worship', allowsClash: true),
      ]);

      expect(
        find.textContaining('Shares this time with Youth Prayer'),
        findsOneWidget,
      );
      expect(find.textContaining('and 1 more'), findsOneWidget);
    });

    testWidgets('asks to turn on the switch, and follows it', (tester) async {
      final container = await pumpNotice(tester, [
        _booking(id: 'a', title: 'Youth Prayer', allowsClash: true),
      ], allowsClash: false);
      expect(
        find.textContaining('Turn on Allow overlap prayers'),
        findsOneWidget,
      );

      container.read(bookingControllerProvider.notifier).setAllowsClash(true);
      await tester.pump();
      expect(find.textContaining('Shares this time with'), findsOneWidget);
    });

    testWidgets('asks for another time when the other refuses overlap', (
      tester,
    ) async {
      await pumpNotice(tester, [
        _booking(id: 'a', title: 'Open Prayer', allowsClash: true),
        _booking(id: 'b', title: 'Private Prayer'),
      ]);

      expect(
        find.textContaining(RegExp("^Private Prayer .* doesn't allow overlap")),
        findsOneWidget,
      );
      expect(find.textContaining('Choose another time.'), findsOneWidget);
    });

    testWidgets('leaves out the booking being edited', (tester) async {
      final saved = _booking(allowsClash: true);
      final container = await pumpNotice(tester, [saved]);
      expect(find.textContaining('Shares this time with'), findsOneWidget);

      container.read(bookingControllerProvider.notifier).setState(saved);
      await tester.pump();
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('checks every occurrence of a recurring booking', (
      tester,
    ) async {
      final container = await pumpNotice(tester, [
        _booking(id: 'a', title: 'Next Week', allowsClash: true, day: 23),
      ]);
      expect(find.byType(Text), findsNothing);

      container.read(bookingControllerProvider.notifier)
        ..setRecurrenceState(RecurrenceState.weekly)
        ..setRecurrenceFrequency(2);
      await tester.pump();
      expect(
        find.textContaining('Shares this time with Next Week (23 Nov'),
        findsOneWidget,
      );
    });
  });
}
