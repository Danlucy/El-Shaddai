import 'package:api/api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:util/util.dart';

final userProvider = NotifierProvider<UserNotifier, AsyncValue<UserModel?>>(
  () => UserNotifier(),
);

// User notifier class
class UserNotifier extends Notifier<AsyncValue<UserModel?>> {
  @override
  AsyncValue<UserModel?> build() {
    return const AsyncValue.loading();
  }

  void setUser(UserModel user) {
    state = AsyncValue.data(user);
  }

  void clearUser() {
    state = const AsyncValue.data(null);
  }

  // ✅ ADDED: Helper getter to check if logged in
  bool get isLoggedIn {
    // Returns true only if we have data and the user model is not null
    return state.value != null;
  }
}

// Updated to use AsyncNotifierProvider
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  () => AuthController(),
);

final authStateChangeProvider = StreamProvider((ref) {
  final authController = ref.watch(authControllerProvider.notifier);
  return authController.authStateChange;
});

// Updated to extend AsyncNotifier instead of StateNotifier
class AuthController extends AsyncNotifier<void> {
  late AuthRepository _authRepository;

  @override
  Future<void> build() async {
    _authRepository = ref.watch(authRepositoryProvider);
    // Initialize with void/empty state
  }

  Stream<User?> get authStateChange => _authRepository.authStateChange;

  Future<void> signInWithApple(BuildContext context) async {
    state = const AsyncValue.loading();

    try {
      final user = await _authRepository.signInWithApple();

      if (user.isLeft()) {
        showFailureSnackBar(context, 'NO DATA');
        state = const AsyncValue.error('NO DATA', StackTrace.empty);
        return;
      }

      user.fold(
        (l) {
          showFailureSnackBar(context, l.message);
          state = AsyncValue.error(l.message, StackTrace.empty);
        },
        (userModel) {
          ref.read(userProvider.notifier).setUser(userModel);
          state = const AsyncValue.data(null);
        },
      );
    } catch (e, stackTrace) {
      showFailureSnackBar(context, e.toString());
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void signInWithGoogle(BuildContext context) async {
    state = const AsyncValue.loading();
    try {
      final userResult = kIsWeb
          ? await _signInWithGoogleWeb()
          : await _authRepository.signInWithGoogle();

      state = const AsyncValue.error('NO DATA', StackTrace.empty);

      userResult.fold(
        (l) => showFailureSnackBar(context, l.message),
        (userModel) => ref.read(userProvider.notifier).setUser(userModel),
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
      showFailureSnackBar(context, "Google sign-in failed: $e");
    }
  }

  Stream<UserModel?> getUserDataStream() async* {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      yield null; // No user logged in
      return;
    }

    // Retry logic with connectivity check
    while (true) {
      try {
        yield* _authRepository.getUserData(
          auth.currentUser!.uid,
        ); // Yield the results of the fetch
        break; // If successful, break the loop
      } catch (e) {
        if (kDebugMode) {
          print('Retrying after error: $e');
          print('Waiting for connectivity...');
        }
        // Wait a short duration before retrying (optional)
        await Future.delayed(const Duration(seconds: 5));
      }
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();

    try {
      await _authRepository.signOutGoogleAccount();
      ref.read(userProvider.notifier).clearUser();
      // The Zoom sign-in is stored per browser. Left behind, the next person to
      // sign in here would create meetings on this user's Zoom account.
      final accessTokenFunction = ref.read(
        accessTokenNotifierProvider.notifier,
      );
      await accessTokenFunction.clearAccessToken();
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  FutureEither<UserModel> _signInWithGoogleWeb() async {
    try {
      final googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');

      final userCredential = await FirebaseAuth.instance.signInWithPopup(
        googleProvider,
      );

      final user = userCredential.user;
      if (user == null) {
        return Left(Failure("No Google user returned"));
      }

      final userModel = await _authRepository.handleUserCreationOrRetrieval(
        userCredential: userCredential,
      );

      return Right(userModel); // ✅ wrap in Right
    } catch (e) {
      return Left(Failure("Google sign-in failed: $e")); // ✅ wrap in Left
    }
  }
}
