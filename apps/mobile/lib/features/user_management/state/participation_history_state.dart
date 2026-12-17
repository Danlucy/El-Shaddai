import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:models/models.dart';

part 'participation_history_state.freezed.dart';

@freezed
sealed class ParticipationHistoryState with _$ParticipationHistoryState {
  const factory ParticipationHistoryState({
    @Default([]) List<ParticipationEventModel> events,
    @Default([]) List<ParticipationSummaryModel> bookings,
    @Default(false) bool hasMore,
    @Default(false) bool loadingMore,
    String? loadMoreError,
  }) = _ParticipationHistoryState;
}
