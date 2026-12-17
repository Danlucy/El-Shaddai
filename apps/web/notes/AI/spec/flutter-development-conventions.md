---
status: current
summary: Flutter conventions for package approval, imports, feature ownership, state, API DTOs, and code generation in apps/web.
read_when: adding a web feature or UI, editing web Dart code, or regenerating providers and models
---

# Flutter development conventions (`apps/web`)

## Selecting packages for a feature or UI

Before developing a new feature or UI, check for suitable third-party packages. Present a few actively maintained, popular options when available, explain their purpose and trade-offs, and obtain the user's explicit approval before installing a package or building the feature around it. If no suitable package exists, explain the result and wait for approval before implementing a custom solution.

Prefer suitable dependencies already declared or resolved in `apps/web/pubspec.yaml` or shared `packages/*`. Declare a transitive dependency directly before importing it. Keep unrelated upgrades separate.

## Imports and generated code

Use `package:website/...` for application imports (note: the Dart package `name:` is `website`, not `web`) and barrel imports (`package:models/models.dart`, `package:repositories/repositories.dart`, `package:util/util.dart`, `package:constants/constants.dart`, `package:api/api.dart`, `package:firebase/firebase.dart`) for shared packages in all new and edited Dart files — never relative `../` imports. Legacy files may still contain older relative imports; adopt full package imports when editing without making unrelated mass rewrites.

Run `dart run build_runner build --delete-conflicting-outputs` from `apps/web/` after changing `@riverpod`, `@freezed`, or `@JsonSerializable` declarations (or `melos run build_runner` from repository root). Never hand-edit `*.g.dart` or `*.freezed.dart` files. Preserve `build.yaml` (`provider_name_strip_pattern: ""`).

## Feature ownership and state

- Use Riverpod 3 providers by default for application and feature state (`@riverpod` codegen for new feature controllers/providers; preserve existing manual `authControllerProvider`, `authStateChangeProvider`, and `userProvider` unless asked).
- Controllers own business logic and state transitions under `lib/features/<feature>/controller/`, paired with Freezed 3 `@freezed sealed class` state objects under `state/`.
- Inspect the existing feature owner before introducing a controller, provider, or state class. Extend it for actions with the same lifecycle. Separate ownership requires an independent lifecycle, reuse, or sufficient complexity.
- Follow the [Riverpod provider naming conventions](riverpod-provider-naming.md) for all variables that read or watch providers.
- Read shared state through Riverpod at the widget that needs it and scope rebuilds with `.select(...)` where appropriate. Keep transient, single-widget state such as hover, focus, animation, or `TextEditingController` local.

## API request DTOs

- Shared API clients and repositories live in `packages/api/` (Zoom OAuth/REST via `Dio` and web `zoomOAuthToken` callable transport) and `packages/repositories/` (Firestore & Firebase Cloud Functions callables in `asia-southeast1`). Web-local PKCE helpers live in `lib/api/pkce_utils.dart`.
- For small callable or API requests (1–4 flat parameters, such as `setBookingParticipation` or `deleteUserAuth`), pass required named parameters directly into the repository or API client method.
- For larger or structured request payloads (5+ fields, nested objects, or reused request shapes), define a dedicated, operation-scoped DTO named `<Action><Entity>DTO` (such as `SubmitBookingDTO`, not a generic `ItemDTO`) so it is not confused with persisted domain models or other operations. (Preserve existing `BookingDTO` in `packages/repositories/lib/src/booking/booking_submission.dart` unless refactoring it explicitly.)
- Match wire key casing to the target endpoint:
  - **Firebase Cloud Functions & Firestore (`functions/src/*.py`, `packages/repositories/`):** `camelCase` — use a lightweight `final class` with `@JsonSerializable(createFactory: false)` for write-only DTOs, or `@freezed sealed class` with `@JsonSerializable(explicitToJson: true)` only when `copyWith`, value equality, or `fromJson` is genuinely needed.
  - **Zoom OAuth & Zoom REST API (`packages/api/`, `zoomOAuthToken`):** `snake_case` — use `@JsonSerializable(createFactory: false, fieldRename: FieldRename.snake)` for write-only DTOs (matching existing `FieldRename.snake` in `ZoomMeetingModel` and `BookingSubmissionZoomOccurrence`).
- Co-locate single-endpoint DTOs in the owning API client or repository file (`packages/api/lib/src/repository/...` or `packages/repositories/lib/src/<domain>/...`) so they share its `.g.dart` part file instead of adding standalone files under `packages/models/`.
- Do not pass feature UI state classes (such as `BookingState` or `ParticipantState`) directly into `packages/api/` or `packages/repositories/`; keep API/repository layers decoupled from feature UI state and file-picker types (`XFile`).

## Widgets and asynchronous work

Name widgets by their UI role (such as `BookingDetailsWidget` or `HoverBorderContainer`) and place them in the owning feature's `widget/` or `widgets/` directory (matching the existing folder name in that feature), with screens/dialogs in `presentations/` and app-wide reusable widgets in `lib/core/widgets/`. Reuse `GlassContainer`, `HoverBorderContainer`, `Loader`, `ConfirmDialog`, `showFailureSnackBar`, `context.colors`, and `.withOpac()`.

Design for responsive web layouts across `MOBILE`, `TABLET`, `DESKTOP`, and `4K` breakpoints (`responsive_framework`), accessible pointer/keyboard interaction, Inter `textTheme` typography, and the Material 3 dark theme (`MaterialTheme.darkScheme()`).

The UI submits work and observes authoritative state via Cloud Functions and Firestore streams. Heavy processing, CORS-restricted token exchange, and transactional integrity run in `functions/` outside the browser thread. Guard `context.mounted` / `ref.mounted` across every `await`. See the [web app scope](PROJECT_GOAL.md) and [AIDOC.md](../../../../AIDOC.md) for command, security, and visual boundaries.
