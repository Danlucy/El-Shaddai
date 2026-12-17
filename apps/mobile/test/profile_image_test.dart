import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/controller/auth_controller.dart';
import 'package:mobile/features/profile/widget/profile_text_field_widgets.dart';
import 'package:models/models.dart';
import 'package:repositories/repositories.dart';
import 'package:util/util.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this._stream);

  final Stream<Map<String, dynamic>> _stream;

  @override
  Stream<Map<String, dynamic>> watchUserProfile(String uid) => _stream;

  @override
  FutureEither<void> updateUserField({
    required String uid,
    required String fieldName,
    required dynamic newValue,
  }) => throw UnimplementedError();

  @override
  FutureEither<String> uploadProfileImage({
    required String uid,
    required Uint8List bytes,
  }) => throw UnimplementedError();

  @override
  FutureEither<void> deleteProfileImage({required String uid}) =>
      throw UnimplementedError();
}

class _SignedInUserNotifier extends UserNotifier {
  @override
  AsyncValue<UserModel?> build() => AsyncValue.data(
    UserModel(
      name: 'Test User',
      uid: 'user-1',
      email: 'test@example.com',
      createdAt: DateTime(2026, 12, 18),
    ),
  );
}

void main() {
  test('UserModel serializes imageUrl and ignores legacy image bytes', () {
    final createdAt = DateTime.utc(2026, 12, 18);
    final user = UserModel.fromJson({
      'name': 'Daniel',
      'uid': 'uid-1',
      'email': 'daniel@example.com',
      'createdAt': Timestamp.fromDate(createdAt),
      'imageUrl': 'https://example.com/avatar.jpg',
      'image': [1, 2, 3],
    });

    expect(user.imageUrl, 'https://example.com/avatar.jpg');

    final json = user.toJson();
    expect(json[UserModel.fields.imageUrl], 'https://example.com/avatar.jpg');
    expect(json.containsKey('image'), isFalse);
  });

  testWidgets('ProfileImage reacts to imageUrl changes from Firestore stream', (
    tester,
  ) async {
    final controller = StreamController<Map<String, dynamic>>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userProvider.overrideWith(_SignedInUserNotifier.new),
          profileRepositoryProvider.overrideWithValue(
            _FakeProfileRepository(controller.stream),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ProfileImage(radius: 40, uid: 'user-1', ableToEdit: false),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    controller.add({'name': 'Test User', UserModel.fields.imageUrl: null});
    await tester.pump();

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.byType(GestureDetector), findsNothing);

    controller.add({
      'name': 'Test User',
      UserModel.fields.imageUrl: 'https://example.com/avatar.jpg',
    });
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('ProfileImage with useStream false renders without stream', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: ProfileImage(
                radius: 22,
                uid: 'user-1',
                ableToEdit: false,
                imageUrl: null,
                useStream: false,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
