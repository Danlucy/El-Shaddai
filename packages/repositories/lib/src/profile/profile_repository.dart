import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:constants/constants.dart';
import 'package:firebase/firebase.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:models/models.dart';
import 'package:util/util.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final firestoreWatcher = ref.watch(firestoreProvider);
  final storageWatcher = ref.watch(storageProvider);
  return ProfileRepository(
    firestore: firestoreWatcher,
    storage: storageWatcher,
  );
});

class ProfileRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  ProfileRepository({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  }) : _firestore = firestore,
       _storage = storage;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirebaseConstants.usersCollection);

  Reference _profileImageRef(String uid) => _storage
      .ref()
      .child(FirebaseConstants.profileImagesStoragePath)
      .child(uid)
      .child(FirebaseConstants.profileAvatarFileName);

  Stream<Map<String, dynamic>> watchUserProfile(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) => snapshot.data() ?? {});
  }

  FutureEither<void> updateUserField({
    required String uid,
    required String fieldName,
    required dynamic newValue,
  }) async {
    try {
      await _users.doc(uid).set({fieldName: newValue}, SetOptions(merge: true));
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to update profile field.'));
    } catch (e) {
      return left(Failure('Failed to update profile field: $e'));
    }
  }

  /// Uploads JPEG avatar bytes to Firebase Cloud Storage and writes the fresh
  /// download URL to `users/{uid}.imageUrl`.
  FutureEither<String> uploadProfileImage({
    required String uid,
    required Uint8List bytes,
  }) async {
    try {
      final imageRef = _profileImageRef(uid);
      await imageRef.putData(
        bytes,
        SettableMetadata(
          contentType: 'image/jpeg',
          cacheControl: 'public,max-age=31536000',
        ),
      );
      final downloadUrl = await imageRef.getDownloadURL();
      await _users.doc(uid).set({
        UserModel.fields.imageUrl: downloadUrl,
      }, SetOptions(merge: true));
      return right(downloadUrl);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to upload profile image.'));
    } catch (e) {
      return left(Failure('Failed to upload profile image: $e'));
    }
  }

  /// Deletes the avatar from Firebase Cloud Storage (ignoring missing objects)
  /// and clears `users/{uid}.imageUrl` in Firestore.
  FutureEither<void> deleteProfileImage({required String uid}) async {
    try {
      try {
        await _profileImageRef(uid).delete();
      } on FirebaseException catch (e) {
        if (e.code != 'object-not-found') {
          rethrow;
        }
      }
      await _users.doc(uid).set({
        UserModel.fields.imageUrl: null,
      }, SetOptions(merge: true));
      return right(null);
    } on FirebaseException catch (e) {
      return left(Failure(e.message ?? 'Failed to delete profile image.'));
    } catch (e) {
      return left(Failure('Failed to delete profile image: $e'));
    }
  }
}
