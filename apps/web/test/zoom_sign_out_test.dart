import 'dart:convert';

import 'package:api/api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repositories/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:website/features/auth/controller/auth_controller.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<void> signOutGoogleAccount() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signing out of the app removes the Zoom sign-in from this '
      'browser', () async {
    SharedPreferences.setMockInitialValues({
      'accessToken': jsonEncode(
        AccessToken(
          token: 'token',
          refreshToken: 'refresh-token',
          duration: DateTime.now().add(const Duration(minutes: 30)),
        ).toJson(),
      ),
    });
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authControllerProvider.future);

    // Nothing watches the Zoom token here, as when signing out from a dialog.
    final authFunction = container.read(authControllerProvider.notifier);
    await authFunction.signOut();

    final authReader = container.read(authControllerProvider);
    expect(authReader.error, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('accessToken'), isNull);
    expect(await container.read(accessTokenNotifierProvider.future), isNull);
  });
}
