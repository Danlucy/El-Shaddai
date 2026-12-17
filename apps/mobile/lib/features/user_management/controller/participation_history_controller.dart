import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:repositories/repositories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../state/participation_history_state.dart';

part 'participation_history_controller.g.dart';

@riverpod
class ParticipationHistoryController extends _$ParticipationHistoryController {
  DocumentSnapshot<Map<String, dynamic>>? _cursor;

  @override
  Future<ParticipationHistoryState> build({
    required String organizationId,
    String? userId,
    String? bookingId,
    bool showBookings = false,
  }) async {
    _cursor = null;
    return _fetch(const ParticipationHistoryState());
  }

  Future<ParticipationHistoryState> _fetch(
    ParticipationHistoryState previous,
  ) async {
    final repository = ref.read(participationHistoryRepositoryProvider);
    if (showBookings) {
      final page = await repository.userBookings(
        organizationId: organizationId,
        userId: userId!,
        after: _cursor,
      );
      if (!ref.mounted) return previous;
      _cursor = page.cursor;
      final all = {
        for (final item in [...previous.bookings, ...page.items]) item.id: item,
      };
      return previous.copyWith(
        bookings: all.values.toList(),
        hasMore: page.hasMore,
        loadingMore: false,
        loadMoreError: null,
      );
    }
    final page = await repository.events(
      organizationId: organizationId,
      userId: userId,
      bookingId: bookingId,
      after: _cursor,
    );
    if (!ref.mounted) return previous;
    _cursor = page.cursor;
    final all = {
      for (final item in [...previous.events, ...page.items]) item.id: item,
    };
    return previous.copyWith(
      events: all.values.toList(),
      hasMore: page.hasMore,
      loadingMore: false,
      loadMoreError: null,
    );
  }

  Future<void> loadMore() async {
    final previous = state.value;
    if (previous == null || previous.loadingMore || !previous.hasMore) return;
    state = AsyncData(
      previous.copyWith(loadingMore: true, loadMoreError: null),
    );
    try {
      final next = await _fetch(previous);
      if (ref.mounted) state = AsyncData(next);
    } catch (_) {
      if (ref.mounted) {
        state = AsyncData(
          previous.copyWith(
            loadMoreError: 'Could not load more history. Please retry.',
          ),
        );
      }
    }
  }
}
