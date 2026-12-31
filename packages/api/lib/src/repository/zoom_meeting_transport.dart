import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';

typedef ZoomMeetingRequest =
    Future<Map<String, dynamic>> Function(Map<String, dynamic> data);

Future<Map<String, dynamic>> requestZoomMeeting(
  Map<String, dynamic> data,
) async {
  final result = await FirebaseFunctions.instanceFor(
    region: 'asia-southeast1',
  ).httpsCallable('createZoomMeeting').call<Map<String, dynamic>>(data);
  return result.data;
}

/// Preserve the existing Zoom token refresh and response handling on web.
/// Firebase supplies its own authentication separately from the Zoom token.
final class ZoomMeetingAdapter implements HttpClientAdapter {
  ZoomMeetingAdapter(this._request);

  final ZoomMeetingRequest _request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final authorization = options.headers['Authorization'];
    if (authorization is! String || !authorization.startsWith('Bearer ')) {
      throw ZoomMeetingException('failed-precondition');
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
      // Only Zoom's 401 triggers refresh. Never replay an ambiguous POST.
      if (error.code == 'failed-precondition') {
        return ResponseBody.fromString('', 401);
      }
      throw ZoomMeetingException(error.code);
    }
  }

  @override
  void close({bool force = false}) {}
}

final class ZoomMeetingException implements Exception {
  ZoomMeetingException(this.code);

  final String code;

  @override
  String toString() => switch (code) {
    'unauthenticated' => 'Sign in to El Shaddai again to create a meeting.',
    'failed-precondition' => 'Reconnect Zoom in Settings or enter a Zoom link.',
    'invalid-argument' => 'Check the Zoom meeting details and passcode.',
    'permission-denied' => 'Zoom denied meeting creation. Enter a Zoom link.',
    'resource-exhausted' => 'Zoom is rate limiting requests. Try again later.',
    _ =>
      'Could not confirm meeting creation. Check Zoom before retrying, '
          'or enter an existing Zoom link.',
  };
}
