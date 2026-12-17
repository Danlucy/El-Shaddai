# Admin booking history — implementation and rollout

Mobile: User Management → Booking History has Bookings and Activity tabs. Booking details also expose Participation history. Entering from a user initially filters to that user; All participants removes the filter. Pages contain 30 records, newest first, with refresh/retry/load-more controls.

Only joins/leaves are recorded. This does not verify meeting attendance or track views/Zoom clicks. No historical import is performed. A first recorded leave can refer to participation that began before launch. Web uses the new participation backend; web admin screens are deferred.

## Data and conventions

- Shared Freezed types: BookingHistorySnapshotModel, ParticipationEventModel, ParticipationSummaryModel; each has its own named folder, generated JSON and barrel export.
- Repositories use generated @riverpod factory providers like UserManagementRepository. App controllers, providers, and state stay in their feature folders. Collection names use FirebaseConstants.
- setBookingParticipation(organizationId, bookingId, joined, requestId) derives identity from Firebase Authentication. In one transaction it updates participation, appends an event, updates a per-user/per-booking summary, and saves an idempotency receipt.
- Under churches/{organizationId}: participationEvents, participationSummaries, participationRequests. Clients cannot write these collections. Receipts cannot be read by clients.
- Snapshots contain title, host, scheduled start/end and venue label, excluding meeting credentials. Deleted bookings use saved details. History has no automatic expiry.
- History reads require admin rights in that organisation. User profile creation cannot assign roles; role updates require admin authority for every affected organisation.

## Toolchain

The installed SDK is Dart 3.14. The old analyzer 7 overrides and resolved generators could not generate code against it. Generator versions and required annotation/router dependencies were aligned, and generated Riverpod providers refreshed. Mobile typed routes use the current builder's public $RouteName mixins. Generated code is never handwritten.

Run flutter pub get and dart run build_runner build in packages/api, packages/models, packages/repositories, apps/mobile and apps/web. Existing Melos pubspec_overrides.yaml files must agree with the tracked analyzer/build-runner constraints. Do not edit generated files manually.

## Production rollout

1. Deploy only functions:setBookingParticipation and firestore:indexes. Wait until indexes are ready. Leave churches/{org}/system/participationHistory absent. The callable supports participation before tracking starts.
2. Release the updated mobile app and web join/leave flow. Verify successful callable participation. Older mobile clients must update before the cutover.
3. Review deployed rules again. The baseline retrieved during implementation allowed unrestricted access recursively. The supplied rules protect participation, history and role assignment while preserving unrelated legacy access. This is not a full application security overhaul.
4. Deploy firestore:rules only after the updated clients are available. This blocks the old direct-write join/leave path.
5. With authorised Application Default Credentials, preview then activate each organisation:

```powershell
functions/.venv/Scripts/python.exe functions/activate_participation_history.py --project el-shadd --organization elShaddai
functions/.venv/Scripts/python.exe functions/activate_participation_history.py --project el-shadd --organization elShaddai --activate
```

Repeat for flamingFire. The script creates a server timestamp, refuses to overwrite a launch boundary, and performs no historical import. Changes before the timestamp are intentionally excluded.

6. Verify join/leave/rejoin from both apps and inspect the mobile admin history. Verify ordinary users and other-organisation admins cannot read history. Check function failures and one event per successful state transition.

Do not silently restore direct client writes as a rollback: that would introduce a history gap. Retain recorded events and the original launch timestamp if the release must be paused. Production deployment/activation is a coordinated release step, separate from implementing and testing the code.

## Tests

```powershell
functions/.venv/Scripts/python.exe -m unittest discover -s functions -p 'test_*.py'
npm --prefix functions/security_tests ci --no-audit --no-fund
firebase emulators:exec --config firebase.history-test.json --project demo-booking-history --only firestore "node --test functions/security_tests/history_rules.test.cjs"
firebase emulators:exec --config firebase.history-test.json --project demo-booking-history --only firestore "functions\.venv\Scripts\python.exe -m unittest discover -s functions -p test_participation_emulator.py"
```

The emulator requires Java 21+. The contention test skips without FIRESTORE_EMULATOR_HOST; emulators:exec runs it against a demo project. Flutter tests cover tabs, pagination, filtered/all-participant booking history, deleted-booking details, access denial, empty/error/retry states, plus the existing app tests.
