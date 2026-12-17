// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participation_history_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(participationHistoryRepository)
final participationHistoryRepositoryProvider =
    ParticipationHistoryRepositoryProvider._();

final class ParticipationHistoryRepositoryProvider
    extends
        $FunctionalProvider<
          ParticipationHistoryRepository,
          ParticipationHistoryRepository,
          ParticipationHistoryRepository
        >
    with $Provider<ParticipationHistoryRepository> {
  ParticipationHistoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'participationHistoryRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$participationHistoryRepositoryHash();

  @$internal
  @override
  $ProviderElement<ParticipationHistoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ParticipationHistoryRepository create(Ref ref) {
    return participationHistoryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ParticipationHistoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ParticipationHistoryRepository>(
        value,
      ),
    );
  }
}

String _$participationHistoryRepositoryHash() =>
    r'cbbbf464627de99c0db9227e64fbb340bc964e4f';
