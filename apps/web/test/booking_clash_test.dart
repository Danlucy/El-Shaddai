import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:util/util.dart';
import 'package:website/features/booking/controller/booking_controller.dart';
import 'package:website/features/booking/controller/data_source.dart';
import 'package:website/features/booking/presentations/booking_details_screen.dart';
import 'package:website/features/booking/presentations/booking_list_screen.dart';
import 'package:website/features/booking/provider/booking_provider.dart';
import 'package:website/features/booking/widget/booking_overlap_notice.dart';
import 'package:website/features/booking/widget/booking_overlap_switch.dart';
import 'package:website/features/booking/widget/overlap_badge.dart';

class _FakeParticipantRepository implements ParticipantRepository {
  @override
  Stream<List<UserModel>> getAllParticipants(String bookingId) =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

BookingModel _booking({
  String id = 'booking-1',
  String title = 'Prayer Watch',
  bool allowsClash = false,
}) {
  return BookingModel(
    id: id,
    title: title,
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

Widget _detailsApp(
  BookingModel booking, {
  List<BookingModel> others = const [],
}) {
  return ProviderScope(
    overrides: [
      getSingleCurrentOrgBookingStreamProvider(
        bookingId: booking.id,
      ).overrideWithValue(AsyncValue.data(booking)),
      getCurrentOrgBookingsStreamProvider.overrideWithValue(
        AsyncValue.data([booking, ...others]),
      ),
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
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);

      bookingFunction.setState(_booking());
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.setChords(null);
      expect(container.read(bookingControllerProvider).allowsClash, isFalse);

      bookingFunction.clearState();
      expect(container.read(bookingControllerProvider).allowsClash, isTrue);
    });

    testWidgets('switch toggles the choice', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
            home: const Scaffold(body: BookingOverlapSwitch()),
          ),
        ),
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

  testWidgets('details list other bookings only for a real overlap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_detailsApp(_booking(allowsClash: true)));
    await tester.pump();
    expect(find.text('Prayer Watch'), findsOneWidget);
    expect(find.text('Also at this time'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      _detailsApp(
        _booking(allowsClash: true),
        others: [_booking(id: 'other', title: 'Youth Prayer')],
      ),
    );
    await tester.pump();
    expect(find.text('Also at this time'), findsOneWidget);
    expect(find.text('Youth Prayer'), findsOneWidget);
  });

  testWidgets('list opens an overlap beside it unless a search hides it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final bookings = [_booking(), _booking(id: 'other', title: 'Youth Prayer')];
    final container = ProviderContainer(
      overrides: [
        getCurrentOrgBookingsStreamProvider.overrideWithValue(
          AsyncValue.data(bookings),
        ),
        participantRepositoryProvider.overrideWithValue(
          _FakeParticipantRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const BookingListScreen()),
        GoRoute(
          path: '/booking/:id',
          builder: (_, state) => Text('Page ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
          routerConfig: router,
          builder: (context, child) => ResponsiveBreakpoints.builder(
            breakpoints: const [
              Breakpoint(start: 0, end: 800, name: TABLET),
              Breakpoint(start: 801, end: double.infinity, name: DESKTOP),
            ],
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();

    // The list starts on the first booking, so the other one is its overlap.
    await tester.tap(find.widgetWithText(ListTile, 'Youth Prayer'));
    await tester.pump();
    expect(container.read(selectedBookingIDNotifierProvider), 'other');
    expect(find.byType(BookingListScreen), findsOneWidget);

    container.read(bookingListSearchQueryProvider.notifier).update('youth');
    await tester.pump();
    await tester.tap(find.widgetWithText(ListTile, 'Prayer Watch'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Page booking-1'), findsOneWidget);
  });

  testWidgets('badge and form notice follow the saved bookings', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        getCurrentOrgBookingsStreamProvider.overrideWithValue(
          AsyncValue.data([
            _booking(),
            _booking(id: 'other', title: 'Youth Prayer', allowsClash: true),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(bookingControllerProvider, (_, _) {});
    final bookingFunction = container.read(bookingControllerProvider.notifier);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(colorScheme: MaterialTheme.darkScheme()),
          home: const Scaffold(
            body: Column(
              children: [
                OverlapBadge(bookingId: 'booking-1'),
                BookingOverlapNotice(),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('1 overlap'), findsOneWidget);
    expect(find.byType(Text), findsOneWidget);

    // Editing the first booking leaves only the other one to overlap with.
    bookingFunction.setState(_booking());
    await tester.pump();
    expect(find.textContaining('Overlaps Youth Prayer'), findsOneWidget);

    bookingFunction.setAllowsClash(true);
    await tester.pump();
    expect(find.textContaining('Shares this time with'), findsOneWidget);

    // Any other booking also meets the first one, which refuses overlap.
    bookingFunction.setState(_booking(id: 'third', allowsClash: true));
    await tester.pump();
    expect(find.textContaining("doesn't allow overlap"), findsOneWidget);
  });
}
