// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participation_history_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ParticipationHistoryController)
final participationHistoryControllerProvider =
    ParticipationHistoryControllerFamily._();

final class ParticipationHistoryControllerProvider
    extends
        $AsyncNotifierProvider<
          ParticipationHistoryController,
          ParticipationHistoryState
        > {
  ParticipationHistoryControllerProvider._({
    required ParticipationHistoryControllerFamily super.from,
    required ({
      String organizationId,
      String? userId,
      String? bookingId,
      bool showBookings,
    })
    super.argument,
  }) : super(
         retry: null,
         name: r'participationHistoryControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$participationHistoryControllerHash();

  @override
  String toString() {
    return r'participationHistoryControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ParticipationHistoryController create() => ParticipationHistoryController();

  @override
  bool operator ==(Object other) {
    return other is ParticipationHistoryControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$participationHistoryControllerHash() =>
    r'f25219fa7c5ed0b6e7889f2e80fd9c55c030ffb4';

final class ParticipationHistoryControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ParticipationHistoryController,
          AsyncValue<ParticipationHistoryState>,
          ParticipationHistoryState,
          FutureOr<ParticipationHistoryState>,
          ({
            String organizationId,
            String? userId,
            String? bookingId,
            bool showBookings,
          })
        > {
  ParticipationHistoryControllerFamily._()
    : super(
        retry: null,
        name: r'participationHistoryControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ParticipationHistoryControllerProvider call({
    required String organizationId,
    String? userId,
    String? bookingId,
    bool showBookings = false,
  }) => ParticipationHistoryControllerProvider._(
    argument: (
      organizationId: organizationId,
      userId: userId,
      bookingId: bookingId,
      showBookings: showBookings,
    ),
    from: this,
  );

  @override
  String toString() => r'participationHistoryControllerProvider';
}

abstract class _$ParticipationHistoryController
    extends $AsyncNotifier<ParticipationHistoryState> {
  late final _$args =
      ref.$arg
          as ({
            String organizationId,
            String? userId,
            String? bookingId,
            bool showBookings,
          });
  String get organizationId => _$args.organizationId;
  String? get userId => _$args.userId;
  String? get bookingId => _$args.bookingId;
  bool get showBookings => _$args.showBookings;

  FutureOr<ParticipationHistoryState> build({
    required String organizationId,
    String? userId,
    String? bookingId,
    bool showBookings = false,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<ParticipationHistoryState>,
              ParticipationHistoryState
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<ParticipationHistoryState>,
                ParticipationHistoryState
              >,
              AsyncValue<ParticipationHistoryState>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(
        organizationId: _$args.organizationId,
        userId: _$args.userId,
        bookingId: _$args.bookingId,
        showBookings: _$args.showBookings,
      ),
    );
  }
}
