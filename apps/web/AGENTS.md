# Web App Guide (`package:website`)

Run Flutter commands for the web app from this directory (`apps/web/`). Follow the [root project guide](../../AGENTS.md), [apps guide](../AGENTS.md), [shared packages guide](../../packages/AGENTS.md), and check the [web spec catalog](notes/AI/spec/README.md) before editing.
For Dart and Flutter tasks, load the relevant skills in `../../.agents/skills/` and `../../.agents/plugins/flutter-skills/skills/`.

- Before editing Dart code, follow the [Flutter development conventions](notes/AI/spec/flutter-development-conventions.md) and existing codebase conventions in [AIDOC.md](../AIDOC.md).
  Before implementing a new feature or UI, obtain the user's approval for the package or custom approach described there.
- When adding or changing a provider or a variable that reads or watches one, follow the
  [Riverpod naming conventions](notes/AI/spec/riverpod-provider-naming.md).
- When changing user flows or system boundaries, review the [web app scope](notes/AI/spec/PROJECT_GOAL.md).
- For repository-wide specs and cross-component contracts, check the [root spec catalog](../../notes/AI/spec/README.md).

## Client–Backend Boundaries & Verification

- **Package & imports:** The folder is `apps/web/`, but the Dart package `name:` in `pubspec.yaml` is `website`. Always use full `package:website/...` imports (and barrel imports such as `package:models/models.dart` for `packages/*`) in new and edited Dart files; never use relative `../` imports or `package:web/...`.
- **Backend boundaries:** Booking creation/updates call `submitBooking` and participation joins/leaves call `setBookingParticipation` in region `asia-southeast1` (`functions/src/`). Direct client writes to `participant/{bookingId}` and participation history collections are blocked by `firestore.rules`. Browser Zoom OAuth token exchange/refresh routes through the authenticated `zoomOAuthToken` callable (`packages/api/lib/src/repository/zoom_token_transport.dart` -> `functions/src/zoom_oauth.py`) because the function holds the Zoom client secret and Zoom does not enable browser CORS.
- **Routing:** Web uses declarative `GoRouter` (`go_router: 16.0.0`) with `StatefulShellRoute.indexedStack` and modal `CustomTransitionPage` sub-routes in `lib/core/router/router.dart`. Keep literal routes declared before parameterized `:id` routes, and do not introduce `go_router_builder` typed routes here.
- **Form factors, build & verification:** Check affected layouts across responsive web form factors (`MOBILE <= 450`, `TABLET <= 800`, `DESKTOP <= 1920`, and `4K` under `responsive_framework`) as well as keyboard/hover affordances. Run `dart run build_runner build --delete-conflicting-outputs` after modifying annotated declarations, then run `flutter analyze` and `flutter test` from `apps/web/`. For production/CI build parity, run `flutter build web --release --target=lib/main.dart` (Firebase Hosting serves `apps/web/build/web`; CI pins Flutter `3.44.6`).
  After substantial Flutter edits or UI changes, hot reload or restart the app.
