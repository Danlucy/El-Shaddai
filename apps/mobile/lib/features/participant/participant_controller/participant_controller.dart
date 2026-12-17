import 'package:repositories/repositories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../auth/controller/auth_controller.dart';
import '../state/participant_state.dart';

part 'participant_controller.g.dart';

@riverpod
class ParticipantController extends _$ParticipantController {
  int _generation = 0;
  String? _requestId;
  bool? _requestedJoined;
  String? _organizationId;

  @override
  ParticipantState build(String bookingId) {
    _generation++;
    _requestId = null;
    _requestedJoined = null;
    _organizationId = ref.watch(organizationControllerProvider).value?.name;
    return ParticipantState(
      userId: ref.watch(userProvider).value?.uid,
      bookingId: bookingId,
    );
  }

  Future<void> addParticipant() => _setJoined(true);
  Future<void> removeParticipant() => _setJoined(false);

  Future<void> _setJoined(bool joined) async {
    if (state.isSubmitting) return;
    final organizationId = _organizationId;
    final bookingId = state.bookingId;
    if (state.userId == null || organizationId == null || bookingId == null) {
      throw 'User or organisation unavailable. Please try again.';
    }
    final repository = ref.read(participationHistoryRepositoryProvider);
    // Keep the same request ID after a lost response; a retry must not replay
    // an old join after a leave from another device.
    if (_requestId == null || _requestedJoined != joined) {
      _requestId = repository.newRequestId();
      _requestedJoined = joined;
    }
    final generation = _generation;
    final keepAlive = ref.keepAlive();
    state = state.copyWith(isSubmitting: true);
    try {
      final result = await repository.setParticipation(
        organizationId: organizationId,
        bookingId: bookingId,
        joined: joined,
        requestId: _requestId!,
      );
      if (!ref.mounted || generation != _generation) return;
      result.fold((failure) => throw failure.message, (_) {
        _requestId = null;
        _requestedJoined = null;
      });
    } finally {
      if (ref.mounted && generation == _generation) {
        state = state.copyWith(isSubmitting: false);
      }
      keepAlive.close();
    }
  }
}
