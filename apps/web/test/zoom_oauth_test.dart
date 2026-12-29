import 'dart:convert';
import 'dart:typed_data';

import 'package:api/api.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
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
  FunctionsError(String code) : super(code: code, message: code);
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

    await zoomDio(tokenFunction).get<dynamic>('https://api.zoom.us/v2/users/me');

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
