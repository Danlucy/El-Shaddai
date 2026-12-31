import 'package:api/api.dart';
import 'package:constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/api/pkce_utils.dart';
import 'package:mobile/core/router/router.dart';
import 'package:mobile/features/auth/controller/zoom_auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ZoomScreen extends ConsumerStatefulWidget {
  const ZoomScreen(this.url, {super.key});
  final String? url;
  @override
  ConsumerState createState() => _ZoomScreenState();
}

class _ZoomScreenState extends ConsumerState<ZoomScreen> {
  late final WebViewController controller;
  final ValueNotifier<String> currentUrl = ValueNotifier<String>("");

  @override
  void initState() {
    super.initState();
    final String codeVerifier = PKCEUtils.generateCodeVerifier();
    final String codeChallenge = PKCEUtils.generateCodeChallenge(codeVerifier);
    PKCEUtils().saveCodeVerifier(codeVerifier);
    final String urld =
        '$zoomLoginBaseUrl'
        '?response_type=code'
        '&client_id=$clientId'
        '&redirect_uri=$redirectUrl'
        '&code_challenge=$codeChallenge'
        '&code_challenge_method=S256';
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(urld));

    // Setting up the navigation delegate to listen for URL changes
    controller.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (url) async {
          ref.read(authTokenNotifierProvider.notifier).startTokenListener();
          SharedPreferences prefs = await SharedPreferences.getInstance();
          currentUrl.value = url; // Update the current URL
          // Check if the URL contains the specific query parameter
          if (url.startsWith(redirectUrl)) {
            final Uri uri = Uri.parse(url);
            final String? code = uri.queryParameters['code'];
            if (code != null) {
              await prefs.setString('userAuthenticationCode', code);
              if (!mounted) return;
              final tokenData = await ref
                  .read(apiRepositoryProvider)
                  .getAccessToken(code, codeVerifier);
              if (!mounted) return;
              ref
                  .read(accessTokenNotifierProvider.notifier)
                  .saveAccessToken(
                    AccessToken(
                      token: tokenData['access_token'],
                      refreshToken: tokenData['refresh_token'],
                      duration: DateTime.now().add(
                        Duration(seconds: tokenData['expires_in']),
                      ),
                    ),
                  );

              navigatorKey.currentState?.pop();
            } else {
              throw Exception('Error: No code found in the URL');
            }
          }
        },
      ),
    );

    // Handle the current URL
    controller.currentUrl().then((url) {
      if (url != null) {
        currentUrl.value = url; // Set the initial URL
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: const [],
        title: ValueListenableBuilder<String>(
          valueListenable: currentUrl,
          builder: (context, url, child) {
            return Text(url.isEmpty ? 'Loading...' : url);
          },
        ),
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}
