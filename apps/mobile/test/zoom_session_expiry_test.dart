// Regression tests for how package:api handles a Zoom sign-in that Zoom no
// longer accepts. Before the fix this surfaced on every booking as a raw
// "DioException [bad response] ... 401" and never recovered.
//
// They drive the real CustomInterceptor against a fake Zoom API and a fake
// zoomOAuthToken Cloud Function.

import 'dart:convert';
import 'dart:typed_data';

import 'package:api/api.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _meetingsUrl = 'https://api.zoom.us/v2/users/me/meetings';
const _liveAccessToken = 'live-access-token';
const _meetingPayload = <String, dynamic>{'topic': 'Prayer Watch', 'type': 2};

final _isSessionExpired = isA<DioException>().having(
  (error) => error.error,
  'error',
  isA<ZoomSessionExpiredException>(),
);

final _isZoomUnavailable = isA<DioException>().having(
  (error) => error.error,
  'error',
  isA<ZoomUnavailableException>(),
);

DateTime get _twoHoursAgo => DateTime.now().subtract(const Duration(hours: 2));
DateTime get _inThirtyMinutes =>
    DateTime.now().add(const Duration(minutes: 30));

class _RecordedRequest {
  _RecordedRequest(this.options, this.body)
    : authorization = _headerValue(options, 'authorization');

  final RequestOptions options;
  final String body;

  /// Captured when the request is sent, because a replay reuses and mutates
  /// the same RequestOptions.
  final String? authorization;
}

String? _headerValue(RequestOptions options, String name) {
  for (final entry in options.headers.entries) {
    if (entry.key.toLowerCase() == name) {
      return entry.value?.toString();
    }
  }
  return null;
}

/// Stands in for the network: records what Dio would have sent and answers
/// with a canned response.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this._respond);

  final ResponseBody Function(_RecordedRequest request) _respond;
  final List<_RecordedRequest> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    final request = _RecordedRequest(options, utf8.decode(bytes));
    requests.add(request);
    return _respond(request);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int statusCode, Map<String, dynamic> body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

/// Mirrors the live endpoint, which answers a missing or unknown token with
/// 401 {"code":124,"message":"Invalid access token."}.
ResponseBody _zoomMeetingsApi(_RecordedRequest request) {
  if (request.authorization == 'Bearer $_liveAccessToken') {
    return _json(201, {
      'id': 1,
      'join_url': 'https://zoom.us/j/1',
      'password': 'pw',
    });
  }
  return _json(401, {'code': 124, 'message': 'Invalid access token.'});
}

/// Stands in for the zoomOAuthToken Cloud Function: records what the app sent
/// and answers with a canned reply or error.
class _FakeTokenFunction {
  _FakeTokenFunction(this._respond);

  final Map<String, dynamic> Function() _respond;
  final List<Map<String, dynamic>> requests = [];

  Future<Map<String, dynamic>> call(Map<String, dynamic> data) async {
    requests.add(data);
    return _respond();
  }
}

class _FunctionsError extends FirebaseFunctionsException {
  _FunctionsError(String code) : super(code: code, message: code);
}

Map<String, dynamic> _refreshAccepted() {
  return {
    'access_token': _liveAccessToken,
    'refresh_token': 'rotated-refresh-token',
    'expires_in': 3599,
  };
}

Map<String, dynamic> _refreshRefused() {
  throw _FunctionsError('failed-precondition');
}

Dio _zoomDio({
  required _RecordingAdapter api,
  required _FakeTokenFunction tokenFunction,
}) {
  return Dio()
    ..httpClientAdapter = api
    ..interceptors.add(
      CustomInterceptor(
        requestToken: tokenFunction.call,
        retryDio: Dio()..httpClientAdapter = api,
      ),
    );
}

/// Stores a Zoom login exactly as AccessTokenNotifier.saveAccessToken does.
void _seedStoredToken({
  required String token,
  required String refreshToken,
  required DateTime expiry,
}) {
  SharedPreferences.setMockInitialValues({
    'accessToken': jsonEncode(
      AccessToken(
        token: token,
        refreshToken: refreshToken,
        duration: expiry,
      ).toJson(),
    ),
  });
}

Future<Map<String, dynamic>?> _storedToken() async {
  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getString('accessToken');
  return stored == null ? null : jsonDecode(stored) as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dead refresh token: nothing is sent to Zoom, the sign-in is removed, '
      'and the caller gets ZoomSessionExpiredException', () async {
    _seedStoredToken(
      token: 'expired-access-token',
      refreshToken: 'dead-refresh-token',
      expiry: _twoHoursAgo,
    );
    final api = _RecordingAdapter(_zoomMeetingsApi);
    final tokenFunction = _FakeTokenFunction(_refreshRefused);
    final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

    await expectLater(
      dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
      throwsA(_isSessionExpired),
    );
    expect(tokenFunction.requests, hasLength(1));
    expect(api.requests, isEmpty);
    expect(await _storedToken(), isNull);

    // The next attempt fails the same clear way with no network call at all.
    await expectLater(
      dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
      throwsA(_isSessionExpired),
    );
    expect(tokenFunction.requests, hasLength(1));
    expect(api.requests, isEmpty);
  });

  test('expired access token with a good refresh token: refreshes, saves the '
      'rotated pair, and sends the request', () async {
    _seedStoredToken(
      token: 'expired-access-token',
      refreshToken: 'good-refresh-token',
      expiry: _twoHoursAgo,
    );
    final api = _RecordingAdapter(_zoomMeetingsApi);
    final tokenFunction = _FakeTokenFunction(_refreshAccepted);
    final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

    final response = await dio.post<dynamic>(
      _meetingsUrl,
      data: _meetingPayload,
    );

    expect(response.statusCode, 201);
    expect(api.requests.single.authorization, 'Bearer $_liveAccessToken');

    expect(tokenFunction.requests.single, {
      'grant_type': 'refresh_token',
      'refresh_token': 'good-refresh-token',
    });

    final stored = await _storedToken();
    expect(stored?['token'], _liveAccessToken);
    expect(stored?['refreshToken'], 'rotated-refresh-token');
  });

  test('Zoom refuses a token the app thought was valid: refreshes once and '
      'replays the request', () async {
    _seedStoredToken(
      token: 'revoked-access-token',
      refreshToken: 'good-refresh-token',
      expiry: _inThirtyMinutes,
    );
    final api = _RecordingAdapter(_zoomMeetingsApi);
    final tokenFunction = _FakeTokenFunction(_refreshAccepted);
    final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

    final response = await dio.post<dynamic>(
      _meetingsUrl,
      data: _meetingPayload,
    );

    expect(response.statusCode, 201);
    expect(api.requests.map((request) => request.authorization).toList(), [
      'Bearer revoked-access-token',
      'Bearer $_liveAccessToken',
    ]);
    expect(tokenFunction.requests, hasLength(1));
    expect((await _storedToken())?['refreshToken'], 'rotated-refresh-token');
  });

  test('Zoom refuses both the access token and the refresh token: the '
      'sign-in is removed', () async {
    _seedStoredToken(
      token: 'revoked-access-token',
      refreshToken: 'dead-refresh-token',
      expiry: _inThirtyMinutes,
    );
    final api = _RecordingAdapter(_zoomMeetingsApi);
    final tokenFunction = _FakeTokenFunction(_refreshRefused);
    final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

    await expectLater(
      dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
      throwsA(_isSessionExpired),
    );
    expect(api.requests, hasLength(1));
    expect(await _storedToken(), isNull);
  });

  // 'unavailable' is offline or a Zoom outage, 'internal' is our own setup (for
  // example a rotated client secret), 'unauthenticated' is the Firebase login.
  for (final code in ['unavailable', 'internal', 'unauthenticated']) {
    test('refresh fails with "$code": the request fails and the sign-in is '
        'kept', () async {
      _seedStoredToken(
        token: 'expired-access-token',
        refreshToken: 'good-refresh-token',
        expiry: _twoHoursAgo,
      );
      final api = _RecordingAdapter(_zoomMeetingsApi);
      final tokenFunction = _FakeTokenFunction(
        () => throw _FunctionsError(code),
      );
      final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

      await expectLater(
        dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
        throwsA(_isZoomUnavailable),
      );
      expect(api.requests, isEmpty);
      expect((await _storedToken())?['refreshToken'], 'good-refresh-token');
    });
  }

  test('Zoom refuses the access token during an outage: the sign-in is '
      'kept', () async {
    _seedStoredToken(
      token: 'revoked-access-token',
      refreshToken: 'good-refresh-token',
      expiry: _inThirtyMinutes,
    );
    final api = _RecordingAdapter(_zoomMeetingsApi);
    final tokenFunction = _FakeTokenFunction(
      () => throw _FunctionsError('unavailable'),
    );
    final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

    await expectLater(
      dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
      throwsA(_isZoomUnavailable),
    );
    expect((await _storedToken())?['refreshToken'], 'good-refresh-token');
  });

  test('two requests at once share a single refresh', () async {
    _seedStoredToken(
      token: 'expired-access-token',
      refreshToken: 'good-refresh-token',
      expiry: _twoHoursAgo,
    );
    final api = _RecordingAdapter(_zoomMeetingsApi);
    // Like Zoom, accept the refresh token once and refuse a reuse.
    var refreshCalls = 0;
    final tokenFunction = _FakeTokenFunction(
      () => refreshCalls++ == 0 ? _refreshAccepted() : _refreshRefused(),
    );
    final dio = _zoomDio(api: api, tokenFunction: tokenFunction);

    final responses = await Future.wait([
      dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
      dio.post<dynamic>(_meetingsUrl, data: _meetingPayload),
    ]);

    expect(responses.map((response) => response.statusCode).toList(), [
      201,
      201,
    ]);
    expect(tokenFunction.requests, hasLength(1));
  });

  for (final (code, matcher) in [
    ('failed-precondition', isA<ZoomSessionExpiredException>()),
    ('unavailable', isA<ZoomUnavailableException>()),
  ]) {
    test('ApiRepository.createMeeting surfaces "$code" as its own '
        'type', () async {
      _seedStoredToken(
        token: 'expired-access-token',
        refreshToken: 'refresh-token',
        expiry: _twoHoursAgo,
      );
      final tokenFunction = _FakeTokenFunction(
        () => throw _FunctionsError(code),
      );
      final repository = ApiRepository(
        requestToken: tokenFunction.call,
        functionDio: _zoomDio(
          api: _RecordingAdapter(_zoomMeetingsApi),
          tokenFunction: tokenFunction,
        ),
      );

      await expectLater(
        repository.createMeeting(
          ZoomMeetingModel(
            startTime: DateTime(2027, 1, 4, 9),
            type: 2,
            defaultPassword: false,
          ),
        ),
        throwsA(matcher),
      );
    });
  }
}
