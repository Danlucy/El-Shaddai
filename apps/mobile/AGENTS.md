# Mobile App Guide (`package:mobile`)

Run Flutter commands for the mobile app from this directory (`apps/mobile/`). Follow the [root project guide](../../AGENTS.md), [apps guide](../AGENTS.md), [shared packages guide](../../packages/AGENTS.md), and check the [mobile spec catalog](notes/AI/spec/README.md) before editing.
For Dart and Flutter tasks, load the relevant skills in `../../.agents/skills/` and `../../.agents/plugins/flutter-skills/skills/`.

- Before editing Dart code, follow the [Flutter development conventions](notes/AI/spec/flutter-development-conventions.md) and existing codebase conventions in [AIDOC.md](../AIDOC.md).
  Before implementing a new feature or UI, obtain the user's approval for the package or custom approach described there.
- When adding or changing a provider or a variable that reads or watches one, follow the
  [Riverpod naming conventions](notes/AI/spec/riverpod-provider-naming.md).
- When changing user flows or system boundaries, review the [mobile app scope](notes/AI/spec/PROJECT_GOAL.md).
- For repository-wide specs and cross-component contracts, check the [root spec catalog](../../notes/AI/spec/README.md).

## Client–Backend Boundaries & Verification

- **Package & imports:** This package's `name:` is `mobile`. Always use full `package:mobile/...` imports (and barrel imports such as `package:models/models.dart` for `packages/*`) in new and edited Dart files; never use relative `../` imports.
- **Backend boundaries:** Booking creation/updates call `submitBooking` and participation joins/leaves call `setBookingParticipation` in region `asia-southeast1` (`functions/src/`). Direct client writes to `participant/{bookingId}` and participation history collections are blocked by `firestore.rules`. Zoom OAuth uses PKCE (`lib/api/pkce_utils.dart`) with `webview_flutter` and `packages/api`, which exchanges and refreshes tokens through the authenticated `zoomOAuthToken` callable. Never call Zoom's token endpoint from the app; that needs the client secret.
- **Routing:** Mobile uses typed `@TypedGoRoute` classes (`go_router` + `go_router_builder` in `lib/core/router/router.dart` + `router.g.dart`). Do not switch to untyped declarative routes.
- **Form factors & verification:** Target Android and iOS portrait phone layouts (`SystemChrome.setPreferredOrientations` locks portrait) across compact and large phone heights, handling keyboard insets and text scaling safely. Run `dart run build_runner build --delete-conflicting-outputs` after modifying annotated declarations, then run `flutter analyze` and `flutter test` from `apps/mobile/`.
  After substantial Flutter edits or UI changes, hot reload or restart the app.
