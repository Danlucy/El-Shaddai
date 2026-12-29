import 'dart:convert';

import 'package:api/src/models/access_token_model/access_token_model.dart';
import 'package:api/src/repository/zoom_token_transport.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Why there is no Zoom access token to send a request with.
sealed class ZoomSessionException implements Exception {
  const ZoomSessionException();
}

/// Thrown when there is no Zoom sign-in that Zoom still accepts, so the user
/// has to sign in to Zoom again. A refused sign-in has already been removed
/// from storage by the time this is thrown.
class ZoomSessionExpiredException extends ZoomSessionException {
  const ZoomSessionExpiredException();

  @override
  String toString() =>
      'ZoomSessionExpiredException: Zoom no longer accepts the stored sign-in.';
}

/// Thrown when the sign-in could not be refreshed for a reason that says
/// nothing about the sign-in itself, such as being offline or a Zoom outage.
/// The sign-in is kept, so trying again later can succeed.
class ZoomUnavailableException extends ZoomSessionException {
  const ZoomUnavailableException();

  @override
  String toString() =>
      'ZoomUnavailableException: The Zoom sign-in could not be refreshed.';
}

class CustomInterceptor extends Interceptor {
  CustomInterceptor({ZoomTokenRequest? requestToken, Dio? retryDio})
    : _requestToken = requestToken ?? requestZoomToken,
      _retryDio = retryDio ?? Dio();

  static const _storageKey = 'accessToken';
  static const _refreshedKey = 'zoomTokenRefreshed';

  /// Shared by every instance, because each ApiRepository builds its own
  /// interceptor. Zoom rotates the refresh token on every use, so a second
  /// refresh running in parallel would be refused.
  static Future<String>? _refreshInFlight;

  final ZoomTokenRequest _requestToken;

  /// Replays a request after a refresh. It has no interceptors, so a second
  /// 401 goes straight back to the caller instead of looping.
  final Dio _retryDio;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final String token;
    try {
      token = await _accessToken(options);
    } on Exception catch (error, stackTrace) {
      // Dio only finishes the request if the handler is called, so nothing may
      // escape from here.
      return handler.reject(_asDioException(options, error, stackTrace));
    }

    options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final alreadyRefreshed = options.extra[_refreshedKey] == true;
    if (err.response?.statusCode != 401 || alreadyRefreshed) {
      return handler.next(err);
    }

    // Zoom refused a token the app still considered valid, for example after
    // the sign-in was revoked or when the device clock is behind. Refresh once
    // and replay the request.
    try {
      final token = await _refreshAccessToken();
      options.headers['Authorization'] = 'Bearer $token';
      handler.resolve(await _retryDio.fetch<dynamic>(options));
    } on DioException catch (error) {
      handler.reject(error);
    } on Exception catch (error, stackTrace) {
      handler.reject(_asDioException(options, error, stackTrace));
    }
  }

  /// Returns a token Zoom should accept, refreshing it first if it has expired.
  Future<String> _accessToken(RequestOptions options) async {
    final stored = await _readStoredToken();
    if (stored == null) throw const ZoomSessionExpiredException();
    if (DateTime.now().isBefore(stored.duration)) return stored.token;

    options.extra[_refreshedKey] = true;
    return _refreshAccessToken();
  }

  /// Joins the refresh that is already running, or starts one.
  Future<String> _refreshAccessToken() {
    return _refreshInFlight ??= _refreshFromStorage().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  /// Exchanges the stored refresh token for a new pair and saves it.
  ///
  /// Throws [ZoomSessionExpiredException], after removing the stored sign-in,
  /// when Zoom refuses the refresh token. Any other failure (offline, timeout,
  /// Zoom outage) throws [ZoomUnavailableException] and keeps the sign-in.
  Future<String> _refreshFromStorage() async {
    // Another browser tab or isolate may have rotated the pair since this one
    // cached it, so read what is actually persisted.
    final stored = await _readStoredToken(reload: true);
    if (stored == null) throw const ZoomSessionExpiredException();

    final publicClientId = stored.publicClientId;
    final Map<String, dynamic> data;
    try {
      data = await _requestToken({
        'grant_type': 'refresh_token',
        'refresh_token': stored.refreshToken,
        if (publicClientId != null) 'client_id': publicClientId,
      });
    } on Exception catch (error) {
      debugPrint('[ZoomOAuth] Refreshing the Zoom sign-in failed: $error');
      if (!_isRefreshRefused(error)) throw const ZoomUnavailableException();
      await _clearStoredToken();
      throw const ZoomSessionExpiredException();
    }

    final accessToken = data['access_token'];
    final refreshToken = data['refresh_token'];
    final expiresIn = data['expires_in'];
    if (accessToken is! String ||
        refreshToken is! String ||
        expiresIn is! num) {
      // Zoom has already retired the old refresh token, and this reply gives
      // nothing to continue with.
      await _clearStoredToken();
      throw const ZoomSessionExpiredException();
    }

    final refreshed = AccessToken(
      token: accessToken,
      refreshToken: refreshToken,
      duration: DateTime.now().add(Duration(seconds: expiresIn.toInt())),
      publicClientId: publicClientId,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(refreshed.toJson()));
    return accessToken;
  }

  /// True when Zoom itself refused the refresh token. zoomOAuthToken reserves
  /// this code for that case.
  bool _isRefreshRefused(Exception error) {
    return error is FirebaseFunctionsException &&
        error.code == 'failed-precondition';
  }

  Future<AccessToken?> _readStoredToken({bool reload = false}) async {
    final prefs = await SharedPreferences.getInstance();
    if (reload) await prefs.reload();
    final stored = prefs.getString(_storageKey);
    if (stored == null) return null;
    return AccessToken.fromJson(json.decode(stored) as Map<String, dynamic>);
  }

  Future<void> _clearStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  DioException _asDioException(
    RequestOptions options,
    Exception error,
    StackTrace stackTrace,
  ) {
    return DioException(
      requestOptions: options,
      error: error,
      stackTrace: stackTrace,
      message: error.toString(),
    );
  }
}
