// Profile image rules, run against the real storage.rules and firestore.rules.
//
// From the repository root:
//   firebase emulators:exec --config firebase.storage-test.json \
//     --project demo-profile-images --only firestore,storage \
//     "node --test functions/security_tests/storage_rules.test.cjs"
const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { resolve } = require('node:path');
const { before, beforeEach, after, test } = require('node:test');
const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDoc } = require('firebase/firestore');
const { ref, uploadBytes, getDownloadURL, deleteObject } = require('firebase/storage');

const MAX_BYTES = 2 * 1024 * 1024;
// Same metadata as ProfileRepository.uploadProfileImage.
const JPEG = { contentType: 'image/jpeg', cacheControl: 'public,max-age=31536000' };
const avatarPath = uid => `profile_images/${uid}/avatar.jpg`;
const readRules = name => readFileSync(resolve(__dirname, '../..', name), 'utf8');

let env;
before(async () => {
  if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_STORAGE_EMULATOR_HOST) {
    throw new Error('Run through firebase emulators:exec with firestore and storage.');
  }
  env = await initializeTestEnvironment({
    projectId: 'demo-profile-images',
    firestore: { rules: readRules('firestore.rules') },
    storage: { rules: readRules('storage.rules') },
  });
});
after(async () => { if (env) await env.cleanup(); });
beforeEach(async () => {
  await Promise.all([env.clearFirestore(), env.clearStorage()]);
  await env.withSecurityRulesDisabled(async context => {
    const db = context.firestore();
    await Promise.all([
      setDoc(doc(db, 'users/admin'), { name: 'Admin', roles: { elShaddai: 'admin' } }),
      setDoc(doc(db, 'users/other-org-admin'), { name: 'Other', roles: { flamingFire: 'admin' } }),
      setDoc(doc(db, 'users/watchman'), { name: 'Watchman', roles: { elShaddai: 'watchman' } }),
      setDoc(doc(db, 'users/member'), { name: 'Member', roles: {}, imageUrl: null }),
    ]);
  });
});

const as = uid => (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext());
const avatar = (caller, owner) => ref(as(caller).storage(), avatarPath(owner));
const upload = (caller, owner, { bytes = new Uint8Array(16), metadata = JPEG } = {}) =>
  uploadBytes(avatar(caller, owner), bytes, metadata);

/** The same three steps, in the same order, as ProfileRepository.uploadProfileImage. */
async function saveProfileImage(caller, owner, bytes) {
  await upload(caller, owner, { bytes });
  const url = await getDownloadURL(avatar(caller, owner));
  await setDoc(doc(as(caller).firestore(), `users/${owner}`), { imageUrl: url }, { merge: true });
  return url;
}

test('only the owner or an admin can upload an avatar', async () => {
  await assertSucceeds(upload('member', 'member'));
  await assertSucceeds(upload('admin', 'member'));
  await assertSucceeds(upload('other-org-admin', 'member'));
  await assertFails(upload('watchman', 'member'));
  await assertFails(upload('no-user-document', 'member'));
  await assertFails(upload(null, 'member'));
});

test('uploads are limited to 2 MB, for new and replaced avatars', async () => {
  await assertFails(upload('member', 'member', { bytes: new Uint8Array(MAX_BYTES + 1) }));
  await assertSucceeds(upload('member', 'member', { bytes: new Uint8Array(MAX_BYTES) }));
  await assertFails(upload('member', 'member', { bytes: new Uint8Array(MAX_BYTES + 1) }));
});

test('uploads must be declared as JPEG', async () => {
  for (const contentType of ['image/png', 'image/svg+xml', 'text/html', undefined]) {
    await assertFails(upload('member', 'member', { metadata: { contentType } }));
  }
});

test('every other Storage path is closed, even to admins', async () => {
  for (const path of ['profile_images/admin/other.jpg', 'profile_images/avatar.jpg', 'anything.jpg']) {
    const target = ref(as('admin').storage(), path);
    await assertFails(uploadBytes(target, new Uint8Array(16), JPEG));
    await assertFails(getDownloadURL(target));
  }
});

test('only the owner or an admin can delete an avatar', async () => {
  await upload('member', 'member');
  await assertFails(deleteObject(avatar('watchman', 'member')));
  await assertFails(deleteObject(avatar(null, 'member')));
  await assertSucceeds(deleteObject(avatar('member', 'member')));

  await upload('member', 'member');
  await assertSucceeds(deleteObject(avatar('admin', 'member')));
});

test('deleting a missing avatar reports object-not-found', async () => {
  // ProfileRepository.deleteProfileImage ignores exactly this error code.
  await assert.rejects(deleteObject(avatar('member', 'member')), { code: 'storage/object-not-found' });
});

test('owner and admin can complete the full save, and anyone can view it', async () => {
  for (const [index, caller] of ['member', 'admin'].entries()) {
    const bytes = new Uint8Array(32).fill(index + 1);
    const url = await saveProfileImage(caller, 'member', bytes);

    const profile = await getDoc(doc(as(null).firestore(), 'users/member'));
    assert.deepEqual(profile.data(), { name: 'Member', roles: {}, imageUrl: url });

    const response = await fetch(url);
    assert.equal(response.status, 200);
    assert.equal(response.headers.get('content-type'), 'image/jpeg');
    assert.deepEqual(new Uint8Array(await response.arrayBuffer()), bytes);
  }
});

test('replacing an avatar gives it a new URL, so cached copies are not reused', async () => {
  const first = await saveProfileImage('member', 'member', new Uint8Array(32).fill(1));
  const second = await saveProfileImage('member', 'member', new Uint8Array(32).fill(2));
  assert.notEqual(second, first);
});
