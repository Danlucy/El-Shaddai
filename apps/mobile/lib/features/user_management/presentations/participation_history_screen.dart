import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';

import '../../../core/router/router.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/participation_history_controller.dart';
import '../provider/participation_history_provider.dart';

String _date(DateTime? value) => value == null
    ? 'Not recorded'
    : DateFormat('d MMM y, h:mm a').format(value.toLocal());

class UserBookingHistoryScreen extends ConsumerWidget {
  const UserBookingHistoryScreen({
    super.key,
    required this.organizationId,
    required this.userId,
  });
  final String organizationId;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _AdminHistoryGuard(
    organizationId: organizationId,
    child: DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Booking history'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Bookings'),
              Tab(text: 'Activity'),
            ],
          ),
        ),
        body: Column(
          children: [
            _HistoryUserName(userId: userId),
            _HistoryNotice(organizationId: organizationId),
            Expanded(
              child: TabBarView(
                children: [
                  HistoryFeedList(
                    organizationId: organizationId,
                    userId: userId,
                    showBookings: true,
                  ),
                  HistoryFeedList(
                    organizationId: organizationId,
                    userId: userId,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HistoryUserName extends ConsumerWidget {
  const _HistoryUserName({required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = historyUserNameProvider(userId);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: ref
          .watch(provider)
          .when(
            data: (name) =>
                Text(name, style: Theme.of(context).textTheme.titleMedium),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Reload user name'),
            ),
          ),
    );
  }
}

class BookingParticipationHistoryScreen extends ConsumerStatefulWidget {
  const BookingParticipationHistoryScreen({
    super.key,
    required this.organizationId,
    required this.bookingId,
    this.userId,
  });
  final String organizationId;
  final String bookingId;
  final String? userId;

  @override
  ConsumerState<BookingParticipationHistoryScreen> createState() =>
      _BookingHistoryState();
}

class _BookingHistoryState
    extends ConsumerState<BookingParticipationHistoryScreen> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) => _AdminHistoryGuard(
    organizationId: widget.organizationId,
    child: Scaffold(
      appBar: AppBar(title: const Text('Participation history')),
      body: Column(
        children: [
          _HistoryNotice(organizationId: widget.organizationId),
          // Keep details scrollable on small screens and with large text.
          Flexible(
            child: SingleChildScrollView(
              child: _BookingHeader(
                organizationId: widget.organizationId,
                bookingId: widget.bookingId,
              ),
            ),
          ),
          if (widget.userId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Selected user')),
                  ButtonSegment(value: true, label: Text('All participants')),
                ],
                selected: {_showAll},
                onSelectionChanged: (selection) =>
                    setState(() => _showAll = selection.single),
              ),
            ),
          Expanded(
            flex: 2,
            child: HistoryFeedList(
              organizationId: widget.organizationId,
              bookingId: widget.bookingId,
              userId: _showAll ? null : widget.userId,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AdminHistoryGuard extends ConsumerWidget {
  const _AdminHistoryGuard({required this.organizationId, required this.child});
  final String organizationId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final org = ref.watch(organizationControllerProvider);
    if (user.isLoading || org.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (user.value?.roles[organizationId] != UserRole.admin ||
        org.value?.name != organizationId) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking history')),
        body: const Center(
          child: Text(
            'Only admins of the selected organisation can view this history.',
          ),
        ),
      );
    }
    return child;
  }
}

class _HistoryNotice extends ConsumerWidget {
  const _HistoryNotice({required this.organizationId});
  final String organizationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = historyStartedAtProvider(organizationId);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: ref
          .watch(provider)
          .when(
            data: (date) => Text(
              date == null || date.isAfter(DateTime.now())
                  ? 'History tracking has not started yet.'
                  : 'History recorded since ${_date(date)}. Earlier participation is not included.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Could not load tracking start date. Retry'),
            ),
            loading: () => const LinearProgressIndicator(),
          ),
    );
  }
}

class _BookingHeader extends ConsumerWidget {
  const _BookingHeader({required this.organizationId, required this.bookingId});
  final String organizationId;
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = historyBookingDetailsProvider(organizationId, bookingId);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ref
          .watch(provider)
          .when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Could not load booking details. Retry'),
            ),
            data: (details) {
              final booking = details.booking;
              if (booking == null) {
                return const Text(
                  'This booking is unavailable and has no saved history.',
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (details.historical)
                    const Text('Historical details · Booking deleted'),
                  Text(
                    booking.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text('Host: ${booking.host}'),
                  Text('${_date(booking.startsAt)} – ${_date(booking.endsAt)}'),
                  Text(
                    booking.venue.isEmpty
                        ? 'Venue not specified'
                        : booking.venue,
                  ),
                ],
              );
            },
          ),
    );
  }
}

class HistoryFeedList extends ConsumerWidget {
  const HistoryFeedList({
    super.key,
    required this.organizationId,
    this.userId,
    this.bookingId,
    this.showBookings = false,
  });
  final String organizationId;
  final String? userId;
  final String? bookingId;
  final bool showBookings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = participationHistoryControllerProvider(
      organizationId: organizationId,
      userId: userId,
      bookingId: bookingId,
      showBookings: showBookings,
    );
    return ref
        .watch(provider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Could not load history. Retry'),
              onPressed: () => ref.invalidate(provider),
            ),
          ),
          data: (feed) {
            final count = showBookings
                ? feed.bookings.length
                : feed.events.length;
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(historyStartedAtProvider(organizationId));
                if (bookingId != null) {
                  ref.invalidate(
                    historyBookingDetailsProvider(organizationId, bookingId!),
                  );
                }
                ref.invalidate(provider);
                await ref.read(provider.future);
              },
              child: ListView.builder(
                key: PageStorageKey((
                  organizationId,
                  userId,
                  bookingId,
                  showBookings,
                )),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: count + 1,
                itemBuilder: (context, index) {
                  if (index == count) {
                    if (count == 0) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No history recorded yet.'),
                      );
                    }
                    if (!feed.hasMore) return const SizedBox(height: 24);
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          if (feed.loadMoreError != null)
                            Text(feed.loadMoreError!),
                          TextButton(
                            onPressed: feed.loadingMore
                                ? null
                                : () => ref.read(provider.notifier).loadMore(),
                            child: Text(
                              feed.loadingMore ? 'Loading...' : 'Load more',
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  if (showBookings) {
                    return _BookingHistoryTile(
                      key: ValueKey(feed.bookings[index].id),
                      summary: feed.bookings[index],
                      organizationId: organizationId,
                    );
                  }
                  final event = feed.events[index];
                  return ListTile(
                    key: ValueKey(event.id),
                    leading: Icon(
                      event.action == ParticipationAction.joined
                          ? Icons.login
                          : Icons.logout,
                    ),
                    title: Text(
                      '${event.userName} ${event.action == ParticipationAction.joined ? 'joined' : 'left'}',
                    ),
                    subtitle: Text(
                      '${event.booking.title}\n${_date(event.occurredAt)}',
                    ),
                    isThreeLine: true,
                    onTap: bookingId != null
                        ? null
                        : () => BookingParticipationHistoryRoute(
                            organizationId: organizationId,
                            bookingId: event.bookingId,
                            userId: event.userId,
                          ).push(context),
                  );
                },
              ),
            );
          },
        );
  }
}

class _BookingHistoryTile extends StatelessWidget {
  const _BookingHistoryTile({
    super.key,
    required this.summary,
    required this.organizationId,
  });
  final ParticipationSummaryModel summary;
  final String organizationId;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(summary.joined ? Icons.event_available : Icons.event_busy),
    title: Text(summary.booking.title),
    subtitle: Text(
      '${_date(summary.booking.startsAt)}\n'
      'Last recorded: ${summary.joined ? 'Joined' : 'Left'} · ${_date(summary.lastActivityAt)}'
      '${summary.firstRecordedJoinAt == null ? '\nOriginal join predates recorded history.' : ''}',
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => BookingParticipationHistoryRoute(
      organizationId: organizationId,
      bookingId: summary.bookingId,
      userId: summary.userId,
    ).push(context),
  );
}
