const { readFileSync } = require('node:fs');
const { resolve } = require('node:path');
const { before, beforeEach, after, test } = require('node:test');
const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');
const { doc, setDoc, updateDoc, getDoc, getDocs, collection, query, where, orderBy } = require('firebase/firestore');

let env;
before(async () => {
  if (!process.env.FIRESTORE_EMULATOR_HOST) throw new Error('Run through firebase emulators:exec.');
  env = await initializeTestEnvironment({
    projectId: 'demo-booking-history',
    firestore: { rules: readFileSync(resolve(__dirname, '../../firestore.rules'), 'utf8') },
  });
});
after(async () => { if (env) await env.cleanup(); });
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async context => {
    const db = context.firestore();
    await Promise.all([
      setDoc(doc(db, 'users/admin'), {roles: {elShaddai: 'admin'}}),
      setDoc(doc(db, 'users/other-admin'), {roles: {flamingFire: 'admin'}}),
      setDoc(doc(db, 'users/member'), {roles: {elShaddai: 'intercessor'}, name: 'Member'}),
      setDoc(doc(db, 'churches/elShaddai/participationEvents/event'), {userId: 'member', bookingId: 'booking', occurredAt: new Date()}),
      setDoc(doc(db, 'churches/elShaddai/participationSummaries/summary'), {userId: 'member', lastActivityAt: new Date()}),
      setDoc(doc(db, 'churches/elShaddai/participationRequests/request'), {userId: 'member'}),
    ]);
  });
});

test('only the organisation admin can read and query history', async () => {
  for (const uid of ['member', 'other-admin', null]) {
    const db = uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'churches/elShaddai/participationEvents/event')));
    await assertFails(getDoc(doc(db, 'churches/elShaddai/participationSummaries/summary')));
  }
  const db = env.authenticatedContext('admin').firestore();
  await assertSucceeds(getDocs(query(collection(db, 'churches/elShaddai/participationEvents'),
    where('userId', '==', 'member'), orderBy('occurredAt', 'desc'))));
  await assertSucceeds(getDocs(query(collection(db, 'churches/elShaddai/participationSummaries'),
    where('userId', '==', 'member'), orderBy('lastActivityAt', 'desc'))));
});

test('even admins cannot forge events, receipts, summaries or launch settings', async () => {
  for (const uid of ['member', 'admin']) {
    const db = env.authenticatedContext(uid).firestore();
    for (const path of ['participationEvents/fake', 'participationSummaries/fake',
      'participationRequests/fake', 'system/participationHistory']) {
      await assertFails(setDoc(doc(db, `churches/elShaddai/${path}`), {fake: true}));
    }
    await assertFails(getDoc(doc(db, 'churches/elShaddai/participationRequests/request')));
    await assertFails(setDoc(doc(db, 'participant/booking'), {participantsId: []}));
  }
});

test('profiles cannot self-elevate or grant another organisation admin', async () => {
  const member = env.authenticatedContext('member').firestore();
  await assertFails(updateDoc(doc(member, 'users/member'), {'roles.elShaddai': 'admin'}));
  await assertSucceeds(updateDoc(doc(member, 'users/member'), {name: 'Updated name'}));
  const newcomer = env.authenticatedContext('new').firestore();
  await assertFails(setDoc(doc(newcomer, 'users/new'), {roles: {elShaddai: 'admin'}}));
  await assertSucceeds(setDoc(doc(newcomer, 'users/new'), {roles: {}}));
  const admin = env.authenticatedContext('admin').firestore();
  await assertFails(updateDoc(doc(admin, 'users/member'), {'roles.flamingFire': 'admin'}));
  await assertSucceeds(updateDoc(doc(admin, 'users/member'), {'roles.elShaddai': 'watchman'}));
});

test('unrelated booking and public participant reads remain available', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertSucceeds(getDoc(doc(db, 'churches/elShaddai/bookings/booking')));
  await assertSucceeds(getDoc(doc(db, 'participant/booking')));
});
