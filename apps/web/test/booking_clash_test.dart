import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:util/util.dart';
import 'package:website/features/booking/controller/booking_controller.dart';
import 'package:website/features/booking/controller/data_source.dart';
import 'package:website/features/booking/presentations/booking_details_screen.dart';
import 'package:website/features/booking/provider/booking_provider.dart';
import 'package:website/features/booking/widget/booking_clash_checkbox.dart';
import 'package:website/features/booking/widget/clashing_badge.dart';

class _FakeParticipantRepository implements ParticipantRepository {
  @override
  Stream<List<UserModel>> getAllParticipants(String bookingId) =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
    location: LocationData(address: null),
    description: 'Description',
    allowsClash: allowsClash,
  );
}

Widget _detailsApp(BookingModel booking) {
  return ProviderScope(
    overrides: [
      getSingleCurrentOrgBookingStreamProvider(
        bookingId: booking.id,
      ).overrideWithValue(AsyncValue.data(booking)),
      participantRepositoryProvider.overrideWithValue(
        _FakeParticipantRepository(),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
      builder: (context, child) => ResponsiveBreakpoints.builder(
        breakpoints: const [
          Breakpoint(start: 0, end: 450, name: MOBILE),
          Breakpoint(start: 451, end: 800, name: TABLET),
          Breakpoint(start: 801, end: 1920, name: DESKTOP),
          Breakpoint(start: 1921, end: double.infinity, name: '4K'),
        ],
        child: child!,
      ),
      home: BookingDetailsScreen(bookingId: booking.id),
    ),
  );
}

void main() {
  test('treats a saved booking without the field as non-clashing', () {
    final json = _booking(allowsClash: true).toJson()..remove('allowsClash');

    expect(BookingModel.fromJson(json).allowsClash, isFalse);
  });

  test('calendar keeps the whole booking', () {
    final booking = _booking(allowsClash: true);
    final converted = AppointmentDataSource([booking])
        .convertAppointmentToObject(
          booking,
          Appointment(
            startTime: booking.timeRange.start,
            endTime: booking.timeRange.end,
          ),
        );

    expect(converted, booking);
  });

  group('booking form', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(bookingControllerProvider, (_, _) {});
    });

    test('keeps the choice when loading and clearing the map pin', () {
      final bookingFunction = container.read(
        bookingControllerProvider.notifier,
      );
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.setState(_booking(allowsClash: true));
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.setChords(null);
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.clearState();
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);
    });

    testWidgets('checkbox toggles the choice', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
            home: const Scaffold(body: BookingClashCheckbox()),
          ),
        ),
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

  testWidgets('details show the badge only for a clashing booking', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_detailsApp(_booking(allowsClash: true)));
    await tester.pump();
    expect(find.byType(ClashingBadge), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_detailsApp(_booking()));
    await tester.pump();
    expect(find.text('Prayer Watch'), findsOneWidget);
    expect(find.byType(ClashingBadge), findsNothing);
  });
}
