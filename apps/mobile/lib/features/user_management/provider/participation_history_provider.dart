import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'participation_history_provider.g.dart';

@riverpod
Future<String> historyUserName(Ref ref, String userId) =>
    ref.watch(participationHistoryRepositoryProvider).userName(userId);

@riverpod
Future<DateTime?> historyStartedAt(Ref ref, String organizationId) => ref
    .watch(participationHistoryRepositoryProvider)
    .trackingStartedAt(organizationId);

@riverpod
Future<({BookingHistorySnapshotModel? booking, bool historical})>
historyBookingDetails(Ref ref, String organizationId, String bookingId) async {
  final repository = ref.watch(participationHistoryRepositoryProvider);
  final current = await repository.currentBooking(organizationId, bookingId);
  if (current != null) return (booking: current, historical: false);
  final events = await repository.events(
    organizationId: organizationId,
    bookingId: bookingId,
  );
  return (booking: events.items.firstOrNull?.booking, historical: true);
}
