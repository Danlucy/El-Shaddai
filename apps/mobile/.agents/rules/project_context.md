# Project Context Rule (`apps/mobile`)

Before mobile frontend work, read [PROJECT_GOAL.md](../../notes/AI/spec/PROJECT_GOAL.md), the
[mobile app rules](../../AGENTS.md), the [apps guide](../../../AGENTS.md), and the [root system guide](../../../../AGENTS.md).

## Key Points to Remember

- **Platform & Runtime Targets:** Primary target is Android and iOS mobile (portrait-locked) using Dart `^3.8.0`, Flutter Material 3 dark theme (`MaterialTheme.darkScheme()`, Inter `textTheme`, `context.colors`, `.withOpac()`), typed `go_router` + `go_router_builder` routes, Riverpod 3 (`flutter_riverpod` + `riverpod_annotation`/`riverpod_generator`, preserving provider names via `build.yaml`), Freezed 3 (`@freezed sealed class`), and `fpdart` `FutureEither<T>`.
- **Backend, Auth & Data Flow:** Backed by Firebase (`el-shadd`: Auth with email/Google/Apple sign-in, Cloud Firestore, Cloud Functions in `asia-southeast1`, FCM + local notifications, Crashlytics, Firebase App Check) plus Zoom OAuth PKCE (`webview_flutter` + `packages/api`). Organization-scoped repositories (`elShaddai`, `flamingFire`) live in `packages/repositories`. Authoritative booking (`submitBooking`) and participation (`setBookingParticipation`) mutations run transactionally in Cloud Functions with idempotency receipts and are observed via Firestore streams.
- Prioritize responsive portrait layouts across compact and large mobile viewports, safe keyboard handling, accessibility, and clean async state management.
- Keep heavy processing asynchronous — never block API responses or the UI thread, and guard `mounted` / `ref.mounted` across async gaps.
- **Import Paths (Mandatory):** Always use full package imports (`package:mobile/...` and shared barrel imports like `package:models/models.dart`), never relative imports (`../`).
