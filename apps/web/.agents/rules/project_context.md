# Project Context Rule (`apps/web`)

Before web frontend work, read [PROJECT_GOAL.md](../../notes/AI/spec/PROJECT_GOAL.md), the
[web app rules](../../AGENTS.md), the [apps guide](../../../AGENTS.md), and the [root system guide](../../../../AGENTS.md).

## Key Points to Remember

- **Platform & Runtime Targets:** Primary target is Flutter Web deployed to Firebase Hosting (`apps/web/build/web`) using Dart `^3.8.0`, Flutter Material 3 dark theme (`MaterialTheme.darkScheme()`, Inter `textTheme`, `FunFont` asset, `context.colors`, `.withOpac()`), `responsive_framework` breakpoints (`MOBILE`, `TABLET`, `DESKTOP`, `4K`), declarative `go_router` (`16.0.0`) with `StatefulShellRoute.indexedStack`, Riverpod 3 (`flutter_riverpod` + `riverpod_annotation`/`riverpod_generator`, preserving provider names via `build.yaml`), Freezed 3 (`@freezed sealed class`), and `fpdart` `FutureEither<T>`.
- **Backend, Auth & Data Flow:** Backed by Firebase (`el-shadd`: Auth, Cloud Firestore, Cloud Storage, Cloud Functions in `asia-southeast1`, Firebase Hosting) plus Zoom OAuth PKCE routed through the authenticated `zoomOAuthToken` callable (required for browser CORS). Organization-scoped repositories (`elShaddai`, `flamingFire`) live in `packages/repositories`. Authoritative booking (`submitBooking`) and participation (`setBookingParticipation`) mutations run transactionally in Cloud Functions with idempotency receipts and are observed via Firestore streams.
- Prioritize responsive layouts across mobile, tablet, desktop, and wide web viewports, hover/keyboard accessibility, and clean async state management.
- Keep heavy processing asynchronous — never block API responses or the UI thread, and guard `mounted` / `ref.mounted` across async gaps.
- **Import Paths (Mandatory):** Always use full package imports (`package:website/...` — note `website`, not `web` — and shared barrel imports like `package:models/models.dart`), never relative imports (`../`).
