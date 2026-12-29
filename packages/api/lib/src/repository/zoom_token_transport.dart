import 'package:cloud_functions/cloud_functions.dart';
import 'package:constants/constants.dart';

/// Sends a Zoom OAuth token request and returns Zoom's reply.
typedef ZoomTokenRequest =
    Future<Map<String, dynamic>> Function(Map<String, dynamic> data);

/// Exchanges or refreshes a Zoom sign-in through the `zoomOAuthToken` Cloud
/// Function, which holds the Zoom client secret so that no app build has to.
///
/// Throws a [FirebaseFunctionsException]. Its code is `failed-precondition`
/// only when Zoom refused the authorization code or refresh token.
Future<Map<String, dynamic>> requestZoomToken(Map<String, dynamic> data) async {
  final result = await FirebaseFunctions.instanceFor(region: 'asia-southeast1')
      .httpsCallable('zoomOAuthToken')
      .call<Map<String, dynamic>>({'client_id': clientId, ...data});
  return result.data;
}
