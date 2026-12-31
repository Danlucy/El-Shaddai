import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';

Future<Map<String, dynamic>> requestZoomMeeting(
  FirebaseFunctions functions,
  Map<String, dynamic> data,
) async {
  final result = await functions
      .httpsCallable('createZoomMeeting')
      .call<Map<String, dynamic>>(data);
  return result.data;
}

/// Keep Dio's existing Zoom session handling while Firebase authenticates
/// the caller separately. No browser request goes to the Zoom REST endpoint.
final class ZoomMeetingAdapter implements HttpClientAdapter {
  ZoomMeetingAdapter(this._request);

  final Future<Map<String, dynamic>> Function(Map<String, dynamic>) _request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final authorization = options.headers['Authorization'];
    if (authorization is! String || !authorization.startsWith('Bearer ')) {
      throw const ZoomMeetingException('zoom-access-token-rejected');
    }
    try {
      final result = await _request({
        'access_token': authorization.substring('Bearer '.length),
        'meeting': options.data,
      });
      return ResponseBody.fromString(
        jsonEncode(result),
        201,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    } on FirebaseFunctionsException catch (error) {
      // Only a definitive Zoom rejection can safely trigger refresh and replay.
      if (error.code == 'unauthenticated' &&
          error.details == 'zoom-access-token-rejected') {
        return ResponseBody.fromString('', 401);
      }
      throw ZoomMeetingException(error.code);
    }
  }

  @override
  void close({bool force = false}) {}
}

final class ZoomMeetingException implements Exception {
  const ZoomMeetingException(this.code);

  final String code;

  @override
  String toString() => switch (code) {
    'unauthenticated' => 'Sign in to El Shaddai again to create a meeting.',
    'zoom-access-token-rejected' =>
      'Reconnect Zoom in Settings or enter a Zoom link.',
    'invalid-argument' => 'Check the Zoom meeting details and passcode.',
    'permission-denied' => 'Zoom denied meeting creation. Enter a Zoom link.',
    'resource-exhausted' => 'Zoom rate limit reached. Try again later.',
    _ =>
      'Could not confirm meeting creation. Check Zoom before retrying, '
          'or enter an existing Zoom link.',
  };
}
