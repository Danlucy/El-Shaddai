import 'package:api/api.dart';
import 'package:api/src/repository/zoom_meeting_transport.dart';
import 'package:api/src/repository/zoom_token_transport.dart';
import 'package:constants/constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiRepository {
  ApiRepository({
    ZoomTokenRequest? requestToken,
    Dio? functionDio,
    ZoomMeetingRequest? requestMeeting,
  }) : _requestToken = requestToken ?? requestZoomToken,
       _functionDio =
           functionDio ?? _meetingClient(requestToken, requestMeeting);

  final ZoomTokenRequest _requestToken;
  final Dio _functionDio;

  static Dio _meetingClient(
    ZoomTokenRequest? requestToken,
    ZoomMeetingRequest? requestMeeting,
  ) {
    final client = Dio();
    final retry = Dio();
    // The interceptor replays a rejected token once using a separate client.
    // Both requests must stay on the callable transport in a browser.
    if (kIsWeb || requestMeeting != null) {
      final adapter = ZoomMeetingAdapter(requestMeeting ?? requestZoomMeeting);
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
          error.response?.statusCode == 401 ? 'failed-precondition' : 'unknown',
        );
      }
      rethrow;
    }
  }
}
