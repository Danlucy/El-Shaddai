// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CalendarDateNotifier)
final calendarDateNotifierProvider = CalendarDateNotifierProvider._();

final class CalendarDateNotifierProvider
    extends $NotifierProvider<CalendarDateNotifier, DateTime> {
  CalendarDateNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'calendarDateNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$calendarDateNotifierHash();

  @$internal
  @override
  CalendarDateNotifier create() => CalendarDateNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$calendarDateNotifierHash() =>
    r'051cb791fa0ece89fc102d095dc0f811f42d5528';

abstract class _$CalendarDateNotifier extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
