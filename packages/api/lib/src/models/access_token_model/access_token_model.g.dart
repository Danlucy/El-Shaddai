// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'access_token_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AccessToken _$AccessTokenFromJson(Map<String, dynamic> json) => _AccessToken(
  token: json['token'] as String,
  refreshToken: json['refreshToken'] as String,
  duration: DateTime.parse(json['duration'] as String),
  publicClientId: json['publicClientId'] as String?,
);

Map<String, dynamic> _$AccessTokenToJson(_AccessToken instance) =>
    <String, dynamic>{
      'token': instance.token,
      'refreshToken': instance.refreshToken,
      'duration': instance.duration.toIso8601String(),
      'publicClientId': instance.publicClientId,
    };

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AccessTokenNotifier)
final accessTokenNotifierProvider = AccessTokenNotifierProvider._();

final class AccessTokenNotifierProvider
    extends $AsyncNotifierProvider<AccessTokenNotifier, AccessToken?> {
  AccessTokenNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accessTokenNotifierProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accessTokenNotifierHash();

  @$internal
  @override
  AccessTokenNotifier create() => AccessTokenNotifier();
}

String _$accessTokenNotifierHash() =>
    r'dd3aa02600f03597dea14a8c67379f23e1ed7421';

abstract class _$AccessTokenNotifier extends $AsyncNotifier<AccessToken?> {
  FutureOr<AccessToken?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AccessToken?>, AccessToken?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AccessToken?>, AccessToken?>,
              AsyncValue<AccessToken?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
