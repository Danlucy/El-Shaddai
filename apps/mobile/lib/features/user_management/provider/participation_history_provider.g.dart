// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participation_history_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(historyUserName)
final historyUserNameProvider = HistoryUserNameFamily._();

final class HistoryUserNameProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  HistoryUserNameProvider._({
    required HistoryUserNameFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'historyUserNameProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$historyUserNameHash();

  @override
  String toString() {
    return r'historyUserNameProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    final argument = this.argument as String;
    return historyUserName(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HistoryUserNameProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$historyUserNameHash() => r'd7d238003da0bfd2deb21c82cdb78465b3d77d2d';

final class HistoryUserNameFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String>, String> {
  HistoryUserNameFamily._()
    : super(
        retry: null,
        name: r'historyUserNameProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HistoryUserNameProvider call(String userId) =>
      HistoryUserNameProvider._(argument: userId, from: this);

  @override
  String toString() => r'historyUserNameProvider';
}

@ProviderFor(historyStartedAt)
final historyStartedAtProvider = HistoryStartedAtFamily._();

final class HistoryStartedAtProvider
    extends
        $FunctionalProvider<
          AsyncValue<DateTime?>,
          DateTime?,
          FutureOr<DateTime?>
        >
    with $FutureModifier<DateTime?>, $FutureProvider<DateTime?> {
  HistoryStartedAtProvider._({
    required HistoryStartedAtFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'historyStartedAtProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$historyStartedAtHash();

  @override
  String toString() {
    return r'historyStartedAtProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DateTime?> create(Ref ref) {
    final argument = this.argument as String;
    return historyStartedAt(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HistoryStartedAtProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$historyStartedAtHash() => r'3f5f4af93db96b6036d6ca6110abb09b9822e227';

final class HistoryStartedAtFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DateTime?>, String> {
  HistoryStartedAtFamily._()
    : super(
        retry: null,
        name: r'historyStartedAtProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HistoryStartedAtProvider call(String organizationId) =>
      HistoryStartedAtProvider._(argument: organizationId, from: this);

  @override
  String toString() => r'historyStartedAtProvider';
}

@ProviderFor(historyBookingDetails)
final historyBookingDetailsProvider = HistoryBookingDetailsFamily._();

final class HistoryBookingDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<({BookingHistorySnapshotModel? booking, bool historical})>,
          ({BookingHistorySnapshotModel? booking, bool historical}),
          FutureOr<({BookingHistorySnapshotModel? booking, bool historical})>
        >
    with
        $FutureModifier<
          ({BookingHistorySnapshotModel? booking, bool historical})
        >,
        $FutureProvider<
          ({BookingHistorySnapshotModel? booking, bool historical})
        > {
  HistoryBookingDetailsProvider._({
    required HistoryBookingDetailsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'historyBookingDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$historyBookingDetailsHash();

  @override
  String toString() {
    return r'historyBookingDetailsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<
    ({BookingHistorySnapshotModel? booking, bool historical})
  >
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<({BookingHistorySnapshotModel? booking, bool historical})> create(
    Ref ref,
  ) {
    final argument = this.argument as (String, String);
    return historyBookingDetails(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is HistoryBookingDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$historyBookingDetailsHash() =>
    r'0dd522522ca9c578d55b2b1222e6bfce6c91d8e6';

final class HistoryBookingDetailsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<({BookingHistorySnapshotModel? booking, bool historical})>,
          (String, String)
        > {
  HistoryBookingDetailsFamily._()
    : super(
        retry: null,
        name: r'historyBookingDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  HistoryBookingDetailsProvider call(String organizationId, String bookingId) =>
      HistoryBookingDetailsProvider._(
        argument: (organizationId, bookingId),
        from: this,
      );

  @override
  String toString() => r'historyBookingDetailsProvider';
}
