import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:repositories/repositories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:util/util.dart';
import 'package:website/features/auth/controller/auth_controller.dart';

part 'profile_controller.g.dart';

@riverpod
class ProfileController extends _$ProfileController {
  @override
  Stream<Map<String, dynamic>> build(String? uid) async* {
    final userWatcher = ref.watch(userProvider).value;
    final targetUid = uid ?? userWatcher?.uid;
    if (targetUid == null) {
      yield {};
      return;
    }

    final profileRepositoryWatcher = ref.watch(profileRepositoryProvider);
    yield* profileRepositoryWatcher.watchUserProfile(targetUid);
  }

  /// ✅ **Update Firestore Field**
  Future<void> updateUserField(String fieldName, dynamic newValue) async {
    final userReader = ref.read(userProvider).value;
    final targetUid = uid ?? userReader?.uid;
    if (targetUid == null) return;

    final profileRepositoryReader = ref.read(profileRepositoryProvider);
    await profileRepositoryReader.updateUserField(
      uid: targetUid,
      fieldName: fieldName,
      newValue: newValue,
    );
  }

  /// ✅ **Pick, Compress, Upload to Cloud Storage & Save URL in Firestore**
  /// Returns `null` on success or picker cancel, or a [Failure] on error.
  Future<Failure?> pickAndSaveImage() async {
    final userReader = ref.read(userProvider).value;
    final targetUid = uid ?? userReader?.uid;
    if (targetUid == null) {
      return Failure('No user is signed in.');
    }

    final XFile? imageFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 90,
    );
    if (imageFile == null) return null;

    final Uint8List? compressedImage = await _compressImage(imageFile);
    if (compressedImage == null) {
      return Failure('Selected file is not a supported image.');
    }

    final profileRepositoryReader = ref.read(profileRepositoryProvider);
    final result = await profileRepositoryReader.uploadProfileImage(
      uid: targetUid,
      bytes: compressedImage,
    );
    return result.fold((failure) => failure, (_) => null);
  }

  /// ✅ **Delete Avatar from Cloud Storage & Clear URL in Firestore**
  /// Returns `null` on success, or a [Failure] on error.
  Future<Failure?> deleteImage() async {
    final userReader = ref.read(userProvider).value;
    final targetUid = uid ?? userReader?.uid;
    if (targetUid == null) {
      return Failure('No user is signed in.');
    }

    final profileRepositoryReader = ref.read(profileRepositoryProvider);
    final result = await profileRepositoryReader.deleteProfileImage(
      uid: targetUid,
    );
    return result.fold((failure) => failure, (_) => null);
  }

  /// 🔹 **Smart Compress & Resize Image to JPEG**
  Future<Uint8List?> _compressImage(XFile imageFile) async {
    final Uint8List imageBytes = await imageFile.readAsBytes();

    final img.Image? image = img.decodeImage(imageBytes);
    if (image == null) return null;

    final img.Image resizedImage = image.width > 512
        ? img.copyResize(image, width: 512)
        : image;

    return Uint8List.fromList(img.encodeJpg(resizedImage, quality: 80));
  }
}
