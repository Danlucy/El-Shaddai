// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_location_component.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TargetNotifier)
final targetNotifierProvider = TargetNotifierProvider._();

final class TargetNotifierProvider
    extends $NotifierProvider<TargetNotifier, LatLng?> {
  TargetNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'targetNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$targetNotifierHash();

  @$internal
  @override
  TargetNotifier create() => TargetNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LatLng? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LatLng?>(value),
    );
  }
}

String _$targetNotifierHash() => r'0fac9919eb756d1405edeb5083b50c0f515393b3';

abstract class _$TargetNotifier extends $Notifier<LatLng?> {
  LatLng? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LatLng?, LatLng?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LatLng?, LatLng?>,
              LatLng?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
