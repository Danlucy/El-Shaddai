// The Firebase reference types are sealed, but the SDK ships no in-memory
// implementation, so these tests implement the few members the app calls.
// ignore_for_file: subtype_of_sealed_class

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase/firebase.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:models/models.dart';
import 'package:website/features/auth/controller/auth_controller.dart';
import 'package:website/features/profile/controller/profile_controller.dart';
import 'package:website/features/profile/widget/profile_widgets.dart';

const _uid = 'user-1';
const _avatarPath = 'profile_images/$_uid/avatar.jpg';
const _maxUploadBytes = 2 * 1024 * 1024; // Limit enforced by storage.rules.
const _pickerChannel = MethodChannel('plugins.flutter.io/image_picker');

class _StoredObject {
  _StoredObject(this.bytes, this.metadata, this.token);

  final Uint8List bytes;
  final SettableMetadata? metadata;
  final int token;
}

/// Records Storage and Firestore calls in one list so tests can check order.
class _Backend {
  final List<String> calls = [];
  late final storage = _InMemoryStorage(calls);
  late final firestore = _InMemoryFirestore(calls);
}

class _InMemoryStorage extends Fake implements FirebaseStorage {
  _InMemoryStorage(this.calls);

  final List<String> calls;
  final Map<String, _StoredObject> objects = {};
  FirebaseException? uploadError;
  FirebaseException? deleteError;
  int uploadCount = 0;

  @override
  Reference ref([String? path]) => _InMemoryReference(this, path ?? '');
}

class _InMemoryReference extends Fake implements Reference {
  _InMemoryReference(this._storage, this._path);

  final _InMemoryStorage _storage;
  final String _path;

  @override
  Reference child(String path) =>
      _InMemoryReference(_storage, _path.isEmpty ? path : '$_path/$path');

  @override
  UploadTask putData(Uint8List data, [SettableMetadata? metadata]) =>
      _InMemoryUploadTask(() async {
        _storage.calls.add('storage.upload');
        final error = _storage.uploadError;
        if (error != null) throw error;
        _storage.objects[_path] = _StoredObject(
          data,
          metadata,
          ++_storage.uploadCount,
        );
        return _FakeTaskSnapshot();
      }());

  @override
  Future<String> getDownloadURL() async {
    _storage.calls.add('storage.getDownloadURL');
    // Each upload gets a new token, as Cloud Storage for Firebase does.
    return 'https://storage.test/$_path?token=${_storage.objects[_path]!.token}';
  }

  @override
  Future<void> delete() async {
    _storage.calls.add('storage.delete');
    final error = _storage.deleteError;
    if (error != null) throw error;
    if (_storage.objects.remove(_path) == null) {
      throw _storageError('object-not-found');
    }
  }
}

class _FakeTaskSnapshot extends Fake implements TaskSnapshot {}

class _InMemoryUploadTask extends Fake implements UploadTask {
  _InMemoryUploadTask(this._result);

  final Future<TaskSnapshot> _result;

  @override
  Future<S> then<S>(
    FutureOr<S> Function(TaskSnapshot) onValue, {
    Function? onError,
  }) => _result.then(onValue, onError: onError);
}

class _InMemoryFirestore extends Fake implements FirebaseFirestore {
  _InMemoryFirestore(this.calls);

  final List<String> calls;
  final Map<String, Map<String, dynamic>> documents = {};
  final StreamController<String> changes = StreamController.broadcast();
  FirebaseException? writeError;

  Map<String, dynamic> user(String uid) => documents['users/$uid'] ?? {};

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _InMemoryCollection(this, path);
}

class _InMemoryCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _InMemoryCollection(this._firestore, this._path);

  final _InMemoryFirestore _firestore;
  final String _path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _InMemoryDocument(_firestore, '$_path/$path');
}

class _InMemoryDocument extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _InMemoryDocument(this._firestore, this._path);

  final _InMemoryFirestore _firestore;
  final String _path;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async {
    _firestore.calls.add('firestore.set');
    final error = _firestore.writeError;
    if (error != null) throw error;
    // Without merge, set() replaces the document, exactly like Firestore.
    _firestore.documents[_path] = {
      if (options?.merge ?? false) ...?_firestore.documents[_path],
      ...data,
    };
    _firestore.changes.add(_path);
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) async* {
    yield _InMemorySnapshot(_firestore.documents[_path]);
    yield* _firestore.changes.stream
        .where((path) => path == _path)
        .map((_) => _InMemorySnapshot(_firestore.documents[_path]));
  }
}

class _InMemorySnapshot extends Fake
    implements DocumentSnapshot<Map<String, dynamic>> {
  _InMemorySnapshot(this._data);

  final Map<String, dynamic>? _data;

  @override
  Map<String, dynamic>? data() => _data;
}

class _StubUserNotifier extends UserNotifier {
  _StubUserNotifier(this._user);

  final UserModel? _user;

  @override
  AsyncValue<UserModel?> build() => AsyncValue.data(_user);
}

FirebaseException _storageError(String code) => FirebaseException(
  plugin: 'firebase_storage',
  code: code,
  message: 'storage/$code',
);

UserModel _user(String uid) => UserModel(
  name: 'Test User',
  uid: uid,
  email: '$uid@example.com',
  createdAt: DateTime(2026, 12, 18),
);

/// Random pixels compress badly, so they are the worst case for upload size.
Uint8List _noisePng({required int width, required int height}) {
  final random = Random(1);
  final image = img.Image(width: width, height: height);
  for (final pixel in image) {
    pixel.setRgb(random.nextInt(256), random.nextInt(256), random.nextInt(256));
  }
  return img.encodePng(image, level: 1);
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late _Backend backend;
  late Directory tempDirectory;
  late List<MethodCall> pickerCalls;

  void pickerReturns(Uint8List? bytes) {
    String? path;
    if (bytes != null) {
      path = '${tempDirectory.path}/picked-image';
      File(path).writeAsBytesSync(bytes);
    }
    binding.defaultBinaryMessenger.setMockMethodCallHandler(_pickerChannel, (
      call,
    ) async {
      pickerCalls.add(call);
      return path;
    });
  }

  ProviderContainer createContainer({UserModel? signedInUser}) {
    final container = ProviderContainer(
      overrides: [
        userProvider.overrideWith(() => _StubUserNotifier(signedInUser)),
        firestoreProvider.overrideWithValue(backend.firestore),
        storageProvider.overrideWithValue(backend.storage),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Keeps the auto-dispose controller alive for the whole test.
  ProfileController controllerFor(ProviderContainer container, [String? uid]) {
    container.listen(profileControllerProvider(uid), (_, _) {});
    return container.read(profileControllerProvider(uid).notifier);
  }

  setUp(() {
    backend = _Backend();
    pickerCalls = [];
    tempDirectory = Directory.systemTemp.createTempSync('profile_image_test');
    backend.firestore.documents['users/$_uid'] = {
      UserModel.fields.name: 'Test User',
      UserModel.fields.imageUrl: null,
    };
  });

  tearDown(() async {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _pickerChannel,
      null,
    );
    await backend.firestore.changes.close();
    tempDirectory.deleteSync(recursive: true);
  });

  group('upload', () {
    test('stores a JPEG in Storage and only its URL in Firestore', () async {
      pickerReturns(_noisePng(width: 1200, height: 800));
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );

      final failure = await profileFunction.pickAndSaveImage();

      expect(failure, isNull);
      expect(backend.storage.objects.keys, [_avatarPath]);

      final stored = backend.storage.objects[_avatarPath]!;
      expect(stored.metadata?.contentType, 'image/jpeg');
      expect(stored.bytes.length, lessThanOrEqualTo(_maxUploadBytes));
      expect(img.decodeJpg(stored.bytes)?.width, 512);

      // The exact map proves three things: the name survived the merge, the
      // value is a URL string, and no legacy `image` byte list was written.
      expect(backend.firestore.user(_uid), {
        UserModel.fields.name: 'Test User',
        UserModel.fields.imageUrl: 'https://storage.test/$_avatarPath?token=1',
      });
    });

    test('asks the picker to limit both dimensions to 512', () async {
      pickerReturns(null);
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );

      await profileFunction.pickAndSaveImage();

      final arguments = pickerCalls.single.arguments as Map<Object?, Object?>;
      expect(arguments['maxWidth'], 512);
      expect(arguments['maxHeight'], 512);
    });

    test('replacing overwrites one object and saves the fresh URL', () async {
      pickerReturns(_noisePng(width: 64, height: 64));
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );

      await profileFunction.pickAndSaveImage();
      await profileFunction.pickAndSaveImage();

      expect(backend.storage.objects.keys, [_avatarPath]);
      expect(
        backend.firestore.user(_uid)[UserModel.fields.imageUrl],
        endsWith('?token=2'),
      );
      const oneUpload = [
        'storage.upload',
        'storage.getDownloadURL',
        'firestore.set',
      ];
      expect(backend.calls, [...oneUpload, ...oneUpload]);
    });

    test("an admin's upload goes to the edited user, not the admin", () async {
      pickerReturns(_noisePng(width: 64, height: 64));
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user('admin-1')),
        _uid,
      );

      expect(await profileFunction.pickAndSaveImage(), isNull);

      expect(backend.storage.objects.keys, [_avatarPath]);
      expect(backend.firestore.documents.keys, ['users/$_uid']);
    });

    test('cancelling the picker changes nothing', () async {
      pickerReturns(null);
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );

      expect(await profileFunction.pickAndSaveImage(), isNull);
      expect(backend.calls, isEmpty);
    });

    test('a file that is not an image is rejected before upload', () async {
      pickerReturns(Uint8List.fromList('not an image'.codeUnits));
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );

      final failure = await profileFunction.pickAndSaveImage();

      expect(failure?.message, 'Selected file is not a supported image.');
      expect(backend.calls, isEmpty);
    });

    test('a signed-out user cannot start an upload', () async {
      pickerReturns(_noisePng(width: 64, height: 64));
      final profileFunction = controllerFor(createContainer());

      final failure = await profileFunction.pickAndSaveImage();

      expect(failure?.message, 'No user is signed in.');
      expect(pickerCalls, isEmpty);
      expect(backend.calls, isEmpty);
    });

    test('a refused upload is reported and leaves Firestore alone', () async {
      pickerReturns(_noisePng(width: 64, height: 64));
      backend.storage.uploadError = _storageError('unauthorized');
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );

      final failure = await profileFunction.pickAndSaveImage();

      expect(failure?.message, 'storage/unauthorized');
      expect(backend.calls, ['storage.upload']);
      expect(backend.firestore.user(_uid)[UserModel.fields.imageUrl], isNull);
    });

    test('a replacement whose Firestore write fails', () async {
      pickerReturns(_noisePng(width: 64, height: 64));
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );
      await profileFunction.pickAndSaveImage();
      backend.firestore.writeError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
        message: 'firestore/unavailable',
      );

      final failure = await profileFunction.pickAndSaveImage();

      expect(failure?.message, 'firestore/unavailable');
      // TODO(human): Assert what Storage and Firestore should hold now.
    }, skip: 'Waiting for the expected partial-failure behaviour.');
  });

  group('delete', () {
    Future<ProfileController> uploadFirst() async {
      pickerReturns(_noisePng(width: 64, height: 64));
      final profileFunction = controllerFor(
        createContainer(signedInUser: _user(_uid)),
      );
      expect(await profileFunction.pickAndSaveImage(), isNull);
      return profileFunction;
    }

    test('removes the object and clears the URL', () async {
      final profileFunction = await uploadFirst();

      expect(await profileFunction.deleteImage(), isNull);

      expect(backend.storage.objects, isEmpty);
      expect(backend.firestore.user(_uid), {
        UserModel.fields.name: 'Test User',
        UserModel.fields.imageUrl: null,
      });
    });

    test('still clears the URL when the object is already gone', () async {
      final profileFunction = await uploadFirst();
      backend.storage.objects.clear();

      expect(await profileFunction.deleteImage(), isNull);
      expect(backend.firestore.user(_uid)[UserModel.fields.imageUrl], isNull);
    });

    test('keeps the URL when Storage refuses the delete', () async {
      final profileFunction = await uploadFirst();
      backend.storage.deleteError = _storageError('unauthorized');

      final failure = await profileFunction.deleteImage();

      expect(failure?.message, 'storage/unauthorized');
      expect(
        backend.firestore.user(_uid)[UserModel.fields.imageUrl],
        endsWith('?token=1'),
      );
    });
  });

  group('avatar widget', () {
    Future<void> pumpAvatar(WidgetTester tester, {bool canEdit = true}) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: createContainer(signedInUser: _user(_uid)),
          child: MaterialApp(
            home: Scaffold(
              body: ProfileImage(uid: _uid, canEdit: canEdit),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    /// Lets the picked file be read from disk, which needs real async.
    Future<void> tapAndSettle(WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.tap(find.byType(ProfileImage));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
    }

    testWidgets('tapping uploads, then shows the Storage URL', (tester) async {
      pickerReturns(_noisePng(width: 64, height: 64));
      await pumpAvatar(tester);
      expect(find.byType(Image), findsNothing);

      await tapAndSettle(tester);

      final image = tester.widget<Image>(find.byType(Image)).image;
      expect(
        image,
        isA<NetworkImage>().having(
          (network) => network.url,
          'url',
          'https://storage.test/$_avatarPath?token=1',
        ),
      );
    });

    testWidgets('a refused upload shows the error', (tester) async {
      pickerReturns(_noisePng(width: 64, height: 64));
      backend.storage.uploadError = _storageError('unauthorized');
      await pumpAvatar(tester);

      await tapAndSettle(tester);

      expect(find.text('storage/unauthorized'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a read-only avatar ignores taps', (tester) async {
      pickerReturns(_noisePng(width: 64, height: 64));
      await pumpAvatar(tester, canEdit: false);

      await tapAndSettle(tester);

      expect(pickerCalls, isEmpty);
      expect(backend.calls, isEmpty);
    });
  });
}
