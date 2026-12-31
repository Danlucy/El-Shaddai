import 'package:api/api.dart';
import 'package:api/src/repository/zoom_meeting_transport.dart';
import 'package:api/src/repository/zoom_token_transport.dart';
import 'package:constants/constants.dart';
import 'package:dio/dio.dart';
import 'package:firebase/firebase.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_repository.g.dart';

@Riverpod(keepAlive: true)
ApiRepository apiRepository(Ref ref) {
  final functionsWatcher = ref.watch(functionsProvider);
  return ApiRepository(
    requestToken: (data) => requestZoomToken(functionsWatcher, data),
    requestMeeting: kIsWeb
        ? (data) => requestZoomMeeting(functionsWatcher, data)
        : null,
  );
}

class ApiRepository {
  ApiRepository({
    required ZoomTokenRequest requestToken,
    Dio? functionDio,
    Future<Map<String, dynamic>> Function(Map<String, dynamic>)? requestMeeting,
  }) : _requestToken = requestToken,
       _functionDio =
           functionDio ?? _meetingClient(requestToken, requestMeeting);

  final ZoomTokenRequest _requestToken;
  final Dio _functionDio;

  static Dio _meetingClient(
    ZoomTokenRequest requestToken,
    Future<Map<String, dynamic>> Function(Map<String, dynamic>)? requestMeeting,
  ) {
    final client = Dio();
    final retry = Dio();
    // The interceptor retries a rejected token on a separate client. Both
    // clients must use Firebase on web, including after a token refresh.
    if (requestMeeting != null) {
      final adapter = ZoomMeetingAdapter(requestMeeting);
      client.httpClientAdapter = adapter;
      retry.httpClientAdapter = adapter;
    }
    client.interceptors.add(
      CustomInterceptor(requestToken: requestToken, retryDio: retry),
    );
    return client;
  }

  /// Exchanges an authorization code for Zoom's token reply.
  Future<Map<String, dynamic>> getAccessToken(
    String code,
    String codeVerifier, {
    String redirectUri = redirectUrl,
    String? publicClientId,
  }) async {
    try {
      return await _requestToken({
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': redirectUri,
        'code_verifier': codeVerifier,
        if (publicClientId != null) 'client_id': publicClientId,
      });
    } catch (e) {
      throw Exception('Error exchanging authorization code $e');
    }
  }

  // Future<Response> getUser(String accessToken, BuildContext context) {
  //   return _functionDio.get('https://api.zoom.us/v2/users/me',
  //       options: Options(headers: {
  //         'Authorization': 'Bearer $accessToken',
  //       }));
  // }

  Future<Response> createMeeting(ZoomMeetingModel meetingData) async {
    try {
      return await _functionDio.post(
        'https://api.zoom.us/v2/users/me/meetings',
        data: meetingData.toApiPayload(),
      );
    } on DioException catch (error) {
      final cause = error.error;
      if (cause != null &&
          (cause is ZoomSessionException || cause is ZoomMeetingException)) {
        Error.throwWithStackTrace(cause, error.stackTrace);
      }
      if (_functionDio.httpClientAdapter is ZoomMeetingAdapter) {
        throw ZoomMeetingException(
          error.response?.statusCode == 401
              ? 'zoom-access-token-rejected'
              : 'unknown',
        );
      }
      rethrow;
    }
  }
}
