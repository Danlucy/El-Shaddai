import 'dart:convert';
import 'dart:typed_data';

import 'package:api/api.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:firebase/firebase.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the zoomOAuthToken Cloud Function. It accepts every request,
/// or fails with [errorCode] when one is given.
class FakeTokenFunction {
  FakeTokenFunction({this.errorCode});

  final String? errorCode;
  late Map<String, dynamic> request;

  Future<Map<String, dynamic>> call(Map<String, dynamic> data) async {
    request = data;
    final code = errorCode;
    if (code != null) throw FunctionsError(code);
    return {
      'access_token': 'test-token',
      'refresh_token': 'next-refresh',
      'expires_in': 3600,
    };
  }
}

class FunctionsError extends FirebaseFunctionsException {
  FunctionsError(String code, {super.details})
    : super(code: code, message: code);
}

class _Functions extends Fake implements FirebaseFunctions {
  final calls = <String>[];

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) {
    calls.add(name);
    return switch (name) {
      'zoomOAuthToken' => _Callable({
        'access_token': 'new-token',
        'refresh_token': 'new-refresh',
        'expires_in': 3600,
      }),
      'createZoomMeeting' => _Callable({'join_url': 'https://zoom.us/j/123'}),
      _ => fail('Unexpected callable $name'),
    };
  }
}

class _Callable extends Fake implements HttpsCallable {
  _Callable(this.data);
  final Map<String, dynamic> data;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async =>
      _Result(data as T);
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);

  @override
  final T data;
}

/// Answers any request with an empty 200, standing in for the Zoom API.
class OkAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Stores a Zoom sign-in whose access token has expired, so the next request
/// has to refresh it.
void seedExpiredSignIn({String? publicClientId}) {
  SharedPreferences.setMockInitialValues({
    'accessToken': jsonEncode(
      AccessToken(
        token: 'old-token',
        refreshToken: 'old-refresh',
        duration: DateTime.now().subtract(const Duration(hours: 1)),
        publicClientId: publicClientId,
      ).toJson(),
    ),
  });
}

Dio zoomDio(FakeTokenFunction tokenFunction) {
  return Dio()
    ..httpClientAdapter = OkAdapter()
    ..interceptors.add(CustomInterceptor(requestToken: tokenFunction.call));
}

Future<AccessToken?> savedSignIn() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('accessToken');
  return saved == null ? null : AccessToken.fromJson(jsonDecode(saved));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Auto Zoom ID on web', () {
    final meeting = ZoomMeetingModel(
      startTime: DateTime.utc(2026, 12, 31, 12),
      type: 2,
      duration: 60,
      topic: 'Prayer watch',
      defaultPassword: false,
    );
    final rejectedToken = FunctionsError(
      'unauthenticated',
      details: 'zoom-access-token-rejected',
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'accessToken': jsonEncode(
          AccessToken(
            token: 'first-token',
            refreshToken: 'first-refresh',
            duration: DateTime.now().add(const Duration(hours: 1)),
          ).toJson(),
        ),
      });
    });

    test('Zoom uses the Functions client from the provider scope', () async {
      final functions = _Functions();
      final container = ProviderContainer.test(
        overrides: [functionsProvider.overrideWithValue(functions)],
      );
      final apiRepositoryReader = container.read(apiRepositoryProvider);
      final token = await apiRepositoryReader.getAccessToken(
        'code',
        'verifier',
      );
      expect(token['access_token'], 'new-token');
      expect(functions.calls, ['zoomOAuthToken']);

      if (kIsWeb) {
        seedExpiredSignIn();
        final result = await apiRepositoryReader.createMeeting(meeting);
        expect(result.data['join_url'], 'https://zoom.us/j/123');
        expect(functions.calls, [
          'zoomOAuthToken',
          'zoomOAuthToken',
          'createZoomMeeting',
        ]);
      }
    });

    test('both creation and the single Zoom 401 retry use Firebase', () async {
      final calls = <Map<String, dynamic>>[];
      final tokenFunction = FakeTokenFunction();
      final repository = ApiRepository(
        requestToken: tokenFunction.call,
        requestMeeting: (data) async {
          calls.add(data);
          if (calls.length == 1) throw rejectedToken;
          return {
            'join_url': 'https://zoom.us/j/123',
            'password': 'pass',
            'occurrences': [
              {'occurrence_id': '1234'},
            ],
          };
        },
      );
      final response = await repository.createMeeting(meeting);
      expect(calls, [
        {'access_token': 'first-token', 'meeting': meeting.toApiPayload()},
        {'access_token': 'test-token', 'meeting': meeting.toApiPayload()},
      ]);
      expect(tokenFunction.request['refresh_token'], 'first-refresh');
      expect(response.data['join_url'], 'https://zoom.us/j/123');
      expect(response.data['password'], 'pass');
      expect(response.data['occurrences'].single['occurrence_id'], '1234');
    });

    test('a second Zoom rejection stops without a refresh loop', () async {
      var calls = 0;
      final repository = ApiRepository(
        requestToken: FakeTokenFunction().call,
        requestMeeting: (_) async {
          calls++;
          throw rejectedToken;
        },
      );
      await expectLater(
        repository.createMeeting(meeting),
        throwsA(predicate((e) => e.toString().startsWith('Reconnect Zoom'))),
      );
      expect(calls, 2);
    });

    for (final (code, message) in [
      ('deadline-exceeded', 'Could not confirm'),
      ('unauthenticated', 'Sign in to El Shaddai'),
      ('permission-denied', 'Zoom denied'),
    ]) {
      test('does not refresh or replay on $code', () async {
        var calls = 0;
        final repository = ApiRepository(
          requestToken: (_) async => fail('Unexpected refresh'),
          requestMeeting: (_) async {
            calls++;
            throw FunctionsError(code);
          },
        );
        await expectLater(
          repository.createMeeting(meeting),
          throwsA(predicate((e) => e.toString().startsWith(message))),
        );
        expect(calls, 1);
        expect((await savedSignIn())?.token, 'first-token');
      });
    }

    test('a refused refresh stops creation before the callable', () async {
      seedExpiredSignIn();
      final repository = ApiRepository(
        requestToken: FakeTokenFunction(errorCode: 'failed-precondition').call,
        requestMeeting: (_) async => fail('Must not create without a token'),
      );
      await expectLater(
        repository.createMeeting(meeting),
        throwsA(isA<ZoomSessionExpiredException>()),
      );
      expect(await savedSignIn(), isNull);
    });
  });

  test('code exchange sends only the code, redirect and verifier', () async {
    final tokenFunction = FakeTokenFunction();
    final data = await ApiRepository(
      requestToken: tokenFunction.call,
    ).getAccessToken('code', 'verifier', redirectUri: 'https://app.test/auth');

    expect(data['access_token'], 'test-token');
    expect(tokenFunction.request, {
      'grant_type': 'authorization_code',
      'code': 'code',
      'redirect_uri': 'https://app.test/auth',
      'code_verifier': 'verifier',
    });
  });

  test('code exchange passes on a public client ID', () async {
    final tokenFunction = FakeTokenFunction();
    await ApiRepository(
      requestToken: tokenFunction.call,
    ).getAccessToken('code', 'verifier', publicClientId: 'public-id');

    expect(tokenFunction.request['client_id'], 'public-id');
  });

  test('public token refresh retains its client ID in storage', () async {
    seedExpiredSignIn(publicClientId: 'public-id');
    final tokenFunction = FakeTokenFunction();

    await zoomDio(
      tokenFunction,
    ).get<dynamic>('https://api.zoom.us/v2/users/me');

    expect(tokenFunction.request, {
      'grant_type': 'refresh_token',
      'refresh_token': 'old-refresh',
      'client_id': 'public-id',
    });
    final saved = await savedSignIn();
    expect(saved?.publicClientId, 'public-id');
    expect(saved?.refreshToken, 'next-refresh');
  });

  test('a refused refresh token removes the sign-in', () async {
    seedExpiredSignIn();

    await expectLater(
      zoomDio(
        FakeTokenFunction(errorCode: 'failed-precondition'),
      ).get<dynamic>('https://api.zoom.us/v2/users/me'),
      throwsA(
        isA<DioException>().having(
          (error) => error.error,
          'error',
          isA<ZoomSessionExpiredException>(),
        ),
      ),
    );
    expect(await savedSignIn(), isNull);
  });

  test('a Zoom outage during a refresh keeps the sign-in', () async {
    seedExpiredSignIn();

    await expectLater(
      zoomDio(
        FakeTokenFunction(errorCode: 'unavailable'),
      ).get<dynamic>('https://api.zoom.us/v2/users/me'),
      throwsA(
        isA<DioException>().having(
          (error) => error.error,
          'error',
          isA<ZoomUnavailableException>(),
        ),
      ),
    );
    expect((await savedSignIn())?.refreshToken, 'old-refresh');
  });

  test('old mobile token JSON remains compatible', () {
    final token = AccessToken.fromJson({
      'token': 'old-token',
      'refreshToken': 'old-refresh',
      'duration': '2026-09-11T12:00:00.000',
    });
    expect(token.publicClientId, isNull);
    final publicToken = token.copyWith(publicClientId: 'public-id');
    expect(
      AccessToken.fromJson(publicToken.toJson()).publicClientId,
      'public-id',
    );
  });
}
