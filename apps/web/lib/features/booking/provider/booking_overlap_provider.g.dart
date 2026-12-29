// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_overlap_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The bookings that share time with each booking, keyed by booking ID.
///
/// Reads every booking rather than the searched list, so a search cannot hide
/// an overlap.

@ProviderFor(bookingOverlaps)
final bookingOverlapsProvider = BookingOverlapsProvider._();

/// The bookings that share time with each booking, keyed by booking ID.
///
/// Reads every booking rather than the searched list, so a search cannot hide
/// an overlap.

final class BookingOverlapsProvider
    extends
        $FunctionalProvider<
          Map<String, List<BookingModel>>,
          Map<String, List<BookingModel>>,
          Map<String, List<BookingModel>>
        >
    with $Provider<Map<String, List<BookingModel>>> {
  /// The bookings that share time with each booking, keyed by booking ID.
  ///
  /// Reads every booking rather than the searched list, so a search cannot hide
  /// an overlap.
  BookingOverlapsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookingOverlapsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookingOverlapsHash();

  @$internal
  @override
  $ProviderElement<Map<String, List<BookingModel>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, List<BookingModel>> create(Ref ref) {
    return bookingOverlaps(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, List<BookingModel>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, List<BookingModel>>>(
        value,
      ),
    );
  }
}

String _$bookingOverlapsHash() => r'324bcaf090a87b5eb1c06fac942d581fe3241bb3';

/// The saved bookings that share time with the booking being created or edited.

@ProviderFor(bookingFormOverlaps)
final bookingFormOverlapsProvider = BookingFormOverlapsProvider._();

/// The saved bookings that share time with the booking being created or edited.

final class BookingFormOverlapsProvider
    extends
        $FunctionalProvider<
          List<BookingModel>,
          List<BookingModel>,
          List<BookingModel>
        >
    with $Provider<List<BookingModel>> {
  /// The saved bookings that share time with the booking being created or edited.
  BookingFormOverlapsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookingFormOverlapsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookingFormOverlapsHash();

  @$internal
  @override
  $ProviderElement<List<BookingModel>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<BookingModel> create(Ref ref) {
    return bookingFormOverlaps(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<BookingModel> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<BookingModel>>(value),
    );
  }
}

String _$bookingFormOverlapsHash() =>
    r'9c3801f2812a4bc67ae5c0678c8bc1960e43c3a3';
