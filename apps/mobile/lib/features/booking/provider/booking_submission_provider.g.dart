// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_submission_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(BookingSubmissionNotifier)
final bookingSubmissionNotifierProvider = BookingSubmissionNotifierProvider._();

final class BookingSubmissionNotifierProvider
    extends
        $NotifierProvider<BookingSubmissionNotifier, BookingSubmissionState> {
  BookingSubmissionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'bookingSubmissionNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$bookingSubmissionNotifierHash();

  @$internal
  @override
  BookingSubmissionNotifier create() => BookingSubmissionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BookingSubmissionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BookingSubmissionState>(value),
    );
  }
}

String _$bookingSubmissionNotifierHash() =>
    r'f211faadfe5835b039ce27440c636ccf09f7b9dc';

abstract class _$BookingSubmissionNotifier
    extends $Notifier<BookingSubmissionState> {
  BookingSubmissionState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<BookingSubmissionState, BookingSubmissionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BookingSubmissionState, BookingSubmissionState>,
              BookingSubmissionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
