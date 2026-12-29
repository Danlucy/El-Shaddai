import 'package:api/api.dart';
import 'package:api/src/repository/zoom_token_transport.dart';
import 'package:constants/constants.dart';
import 'package:dio/dio.dart';

class ApiRepository {
  ApiRepository({ZoomTokenRequest? requestToken, Dio? functionDio})
    : _requestToken = requestToken ?? requestZoomToken,
      _functionDio =
          functionDio ?? (Dio()..interceptors.add(CustomInterceptor()));

  final ZoomTokenRequest _requestToken;
  final Dio _functionDio;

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
    print('josn data $meetingData');
    final Response response;
    try {
      response = await _functionDio.post(
        'https://api.zoom.us/v2/users/me/meetings',
        data: meetingData.toApiPayload(),
      );
    } on DioException catch (error) {
      // Hand callers a sign-in problem as its own type, so they do not have to
      // unpack Dio's wrapper.
      final cause = error.error;
      if (cause is ZoomSessionException) {
        Error.throwWithStackTrace(cause, error.stackTrace);
      }
      rethrow;
    }

    print('Getting Meeting Response:');
    print(response);

    return response;
  }
}
