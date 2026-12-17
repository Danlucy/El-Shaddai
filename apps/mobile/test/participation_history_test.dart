import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/features/auth/controller/auth_controller.dart';
import 'package:mobile/features/user_management/presentations/participation_history_screen.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';

final _booking = BookingHistorySnapshotModel(
  title: 'Morning prayer',
  host: 'Host',
  venue: 'Hall',
  startsAt: DateTime(2026, 12, 1, 9),
  endsAt: DateTime(2026, 12, 1, 10),
);

class _HistoryRepository implements ParticipationHistoryRepository {
  bool fail = false;
  bool deleted = false;
  bool empty = false;
  int pages = 0;
  final List<String?> filters = [];

  @override
  Future<String> userName(String userId) async => 'Alice';

  @override
  Future<DateTime?> trackingStartedAt(String organizationId) async =>
      DateTime(2026, 1, 1);

  @override
  Future<BookingHistorySnapshotModel?> currentBooking(
    String organizationId,
    String bookingId,
  ) async => deleted ? null : _booking;

  @override
  Future<HistoryPage<ParticipationSummaryModel>> userBookings({
    required String organizationId,
    required String userId,
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    if (fail) throw Exception('Offline');
    pages++;
    return HistoryPage(
      empty
          ? []
          : [
              ParticipationSummaryModel(
                id: 'summary-$pages',
                userId: userId,
                bookingId: 'booking-$pages',
                joined: false,
                lastActivityAt: DateTime(2026, 11, pages),
                booking: _booking,
              ),
            ],
      null,
      !empty && pages == 1,
    );
  }

  @override
  Future<HistoryPage<ParticipationEventModel>> events({
    required String organizationId,
    String? userId,
    String? bookingId,
    DocumentSnapshot<Map<String, dynamic>>? after,
  }) async {
    if (fail) throw Exception('Offline');
    filters.add(userId);
    return HistoryPage(
      empty
          ? []
          : [
              ParticipationEventModel(
                id: 'event',
                userId: 'alice',
                userName: 'Alice',
                bookingId: 'booking',
                action: ParticipationAction.left,
                occurredAt: DateTime(2026, 11, 2),
                booking: _booking,
              ),
            ],
      null,
      false,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _User extends UserNotifier {
  _User(this.role);
  final UserRole role;
  @override
  AsyncValue<UserModel?> build() => AsyncData(
    UserModel(
      name: 'Admin',
      uid: 'admin',
      email: 'admin@example.com',
      roles: {'elShaddai': role},
      createdAt: DateTime(2026),
    ),
  );
}

class _Org extends OrganizationController {
  @override
  Future<OrganizationsID> build() async => OrganizationsID.elShaddai;
}

Future<void> _pump(
  WidgetTester tester,
  _HistoryRepository repository,
  Widget child, {
  UserRole role = UserRole.admin,
  GoRouter? router,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        participationHistoryRepositoryProvider.overrideWithValue(repository),
        userProvider.overrideWith(() => _User(role)),
        organizationControllerProvider.overrideWith(_Org.new),
      ],
      child: router == null ? MaterialApp(home: child) : MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const userScreen = UserBookingHistoryScreen(
    organizationId: 'elShaddai',
    userId: 'alice',
  );

  testWidgets('opening a booking preserves the selected user filter', (tester) async {
    final repository = _HistoryRepository();
    final router = GoRouter(initialLocation: '/user', routes: [
      GoRoute(path: '/user', builder: (_, _) => userScreen),
      GoRoute(path: '/organisations/:organizationId/bookings/:bookingId/history',
        builder: (_, state) => BookingParticipationHistoryScreen(
          organizationId: state.pathParameters['organizationId']!,
          bookingId: state.pathParameters['bookingId']!, userId: state.uri.queryParameters['user-id'],
        )),
    ]);
    addTearDown(router.dispose);
    await _pump(tester, repository, userScreen, router: router);
    await tester.tap(find.text('Morning prayer'));
    await tester.pumpAndSettle();
    expect(find.text('Participation history'), findsOneWidget);
    expect(find.text('Selected user'), findsOneWidget);
    expect(repository.filters.last, 'alice');
  });

  testWidgets('failed load more keeps earlier records and can retry', (tester) async {
    final repository = _HistoryRepository();
    await _pump(tester, repository, userScreen);
    repository.fail = true;
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Morning prayer'), findsOneWidget);
    expect(find.text('Could not load more history. Please retry.'), findsOneWidget);
    repository.fail = false;
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Morning prayer'), findsNWidgets(2));
  });

  testWidgets('booking history fits a small phone with larger text', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pump(tester, _HistoryRepository(), MediaQuery(
      data: const MediaQueryData(size: Size(360, 640), textScaler: TextScaler.linear(1.6)),
      child: const BookingParticipationHistoryScreen(
        organizationId: 'elShaddai', bookingId: 'booking', userId: 'alice'),
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('All participants'), findsOneWidget);
  });

  testWidgets('user bookings, timeline and loading more', (tester) async {
    final repository = _HistoryRepository();
    await _pump(tester, repository, userScreen);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Morning prayer'), findsOneWidget);
    expect(find.textContaining('Original join predates'), findsOneWidget);
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Morning prayer'), findsNWidgets(2));
    expect(find.text('Load more'), findsNothing);
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Alice left'), findsOneWidget);
    expect(repository.filters.last, 'alice');
  });

  testWidgets('booking details start filtered and can show everyone', (
    tester,
  ) async {
    final repository = _HistoryRepository();
    await _pump(
      tester,
      repository,
      const BookingParticipationHistoryScreen(
        organizationId: 'elShaddai',
        bookingId: 'booking',
        userId: 'alice',
      ),
    );
    expect(find.text('Host: Host'), findsOneWidget);
    expect(repository.filters.last, 'alice');
    await tester.tap(find.text('All participants'));
    await tester.pumpAndSettle();
    expect(repository.filters.last, isNull);
  });

  testWidgets('deleted booking displays saved historical details', (
    tester,
  ) async {
    await _pump(
      tester,
      _HistoryRepository()..deleted = true,
      const BookingParticipationHistoryScreen(
        organizationId: 'elShaddai',
        bookingId: 'booking',
      ),
    );
    expect(find.text('Historical details · Booking deleted'), findsOneWidget);
    expect(find.text('Morning prayer'), findsOneWidget);
  });

  testWidgets('non-admin is denied before any history query', (tester) async {
    final repository = _HistoryRepository();
    await _pump(tester, repository, userScreen, role: UserRole.intercessor);
    expect(find.textContaining('Only admins'), findsOneWidget);
    expect(repository.pages, 0);
    expect(repository.filters, isEmpty);
  });

  testWidgets('empty state and recovery from a failed request', (tester) async {
    final repository = _HistoryRepository()..fail = true;
    await _pump(tester, repository, userScreen);
    expect(find.text('Could not load history. Retry'), findsOneWidget);
    repository
      ..fail = false
      ..empty = true;
    await tester.tap(find.text('Could not load history. Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No history recorded yet.'), findsOneWidget);
  });
}
