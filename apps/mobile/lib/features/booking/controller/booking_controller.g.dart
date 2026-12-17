// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BookingVenueState)
final bookingVenueStateProvider = BookingVenueStateProvider._();

final class BookingVenueStateProvider
    extends $NotifierProvider<BookingVenueState, BookingVenueComponent> {
  BookingVenueStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookingVenueStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookingVenueStateHash();

  @$internal
  @override
  BookingVenueState create() => BookingVenueState();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookingVenueComponent value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookingVenueComponent>(value),
    );
  }
}

String _$bookingVenueStateHash() => r'd26781d813c1dd924bc2e9c7ceff55be49af57ed';

abstract class _$BookingVenueState extends $Notifier<BookingVenueComponent> {
  BookingVenueComponent build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BookingVenueComponent, BookingVenueComponent>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BookingVenueComponent, BookingVenueComponent>,
              BookingVenueComponent,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(BookingController)
final bookingControllerProvider = BookingControllerProvider._();

final class BookingControllerProvider
    extends $NotifierProvider<BookingController, BookingState> {
  BookingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookingControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookingControllerHash();

  @$internal
  @override
  BookingController create() => BookingController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookingState>(value),
    );
  }
}

String _$bookingControllerHash() => r'a9efd589aad242c11ab63b9f373613498fafcdd7';

abstract class _$BookingController extends $Notifier<BookingState> {
  BookingState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BookingState, BookingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BookingState, BookingState>,
              BookingState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
