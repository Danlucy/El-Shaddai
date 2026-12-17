// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ParticipantController)
final participantControllerProvider = ParticipantControllerFamily._();

final class ParticipantControllerProvider
    extends $NotifierProvider<ParticipantController, ParticipantState> {
  ParticipantControllerProvider._({
    required ParticipantControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'participantControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$participantControllerHash();

  @override
  String toString() {
    return r'participantControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ParticipantController create() => ParticipantController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ParticipantState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ParticipantState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ParticipantControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$participantControllerHash() =>
    r'0adf0b079a5d49d5490d05b54b82189c4a0ab3a6';

final class ParticipantControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ParticipantController,
          ParticipantState,
          ParticipantState,
          ParticipantState,
          String
        > {
  ParticipantControllerFamily._()
    : super(
        retry: null,
        name: r'participantControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ParticipantControllerProvider call(String bookingId) =>
      ParticipantControllerProvider._(argument: bookingId, from: this);

  @override
  String toString() => r'participantControllerProvider';
}

abstract class _$ParticipantController extends $Notifier<ParticipantState> {
  late final _$args = ref.$arg as String;
  String get bookingId => _$args;

  ParticipantState build(String bookingId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ParticipantState, ParticipantState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ParticipantState, ParticipantState>,
              ParticipantState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
