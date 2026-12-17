// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'organization_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(OrganizationController)
final organizationControllerProvider = OrganizationControllerProvider._();

final class OrganizationControllerProvider
    extends $AsyncNotifierProvider<OrganizationController, OrganizationsID> {
  OrganizationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'organizationControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$organizationControllerHash();

  @$internal
  @override
  OrganizationController create() => OrganizationController();
}

String _$organizationControllerHash() =>
    r'409d06e6511403fdfcb241f3a10ea03b90c7c4c4';

abstract class _$OrganizationController
    extends $AsyncNotifier<OrganizationsID> {
  FutureOr<OrganizationsID> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<OrganizationsID>, OrganizationsID>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<OrganizationsID>, OrganizationsID>,
              AsyncValue<OrganizationsID>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
