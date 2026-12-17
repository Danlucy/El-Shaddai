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

String _$bookingControllerHash() => r'b124f62bfe7ef103c9abaecd69f3519ddaa4f792';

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

@ProviderFor(SelectedBookingIDNotifier)
final selectedBookingIDNotifierProvider = SelectedBookingIDNotifierProvider._();

final class SelectedBookingIDNotifierProvider
    extends $NotifierProvider<SelectedBookingIDNotifier, String> {
  SelectedBookingIDNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedBookingIDNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedBookingIDNotifierHash();

  @$internal
  @override
  SelectedBookingIDNotifier create() => SelectedBookingIDNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$selectedBookingIDNotifierHash() =>
    r'538d82f82b3337b8a01e113e4e67c0e134859b6a';

abstract class _$SelectedBookingIDNotifier extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
