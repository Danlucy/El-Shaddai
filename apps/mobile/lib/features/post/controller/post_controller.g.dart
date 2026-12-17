// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PostController)
final postControllerProvider = PostControllerProvider._();

final class PostControllerProvider
    extends $NotifierProvider<PostController, PostState> {
  PostControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'postControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$postControllerHash();

  @$internal
  @override
  PostController create() => PostController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PostState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PostState>(value),
    );
  }
}

String _$postControllerHash() => r'fd2002551826765faa178f622e71f61ae797b497';

abstract class _$PostController extends $Notifier<PostState> {
  PostState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PostState, PostState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PostState, PostState>,
              PostState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
