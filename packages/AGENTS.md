# Shared Packages Guide

Follow the [working rules for all agents](../AGENTS.md#working-rules-for-all-agents), verification, documentation, and reporting instructions in the root guide. Project skills live in `../.agents/skills/` and `../.agents/plugins/flutter-skills/skills/`.

## Package Ownership (`packages/*`)

Each shared package uses a barrel + `src/` structure (`lib/<pkg>.dart` re-exporting `lib/src/...`) and is consumed via local path dependencies from `apps/mobile` and `apps/web`:

- `packages/api/` (`package:api`) — Zoom HTTP client (`ApiRepository`, `CustomInterceptor`), callable token transport for both apps (`zoom_token_transport.dart` -> `zoomOAuthToken`), and Zoom models (`AccessTokenModel`, `ZoomMeetingModel`, `RecurrenceConfigurationModel`). Includes `build.yaml` (`provider_name_strip_pattern: ""`).
- `packages/constants/` (`package:constants`) — `FirebaseConstants` collection/document keys, shared Material 3 dark theme (`MaterialTheme`, `textTheme`, `ThemeExtension`, `ColorUtils`), and gitignored `lib/src/constants.dart` (never commit secrets or API keys).
- `packages/firebase/` (`package:firebase`) — `DefaultFirebaseOptions` and Riverpod Firebase instance providers (`firestoreProvider`, `authProvider`, `storageProvider`).
- `packages/models/` (`package:models`) — Freezed 3 (`@freezed sealed class`) domain models (`UserModel`, `BookingModel`, `ParticipantModel`, `PostModel`, `ParticipationEventModel`, `ParticipationSummaryModel`, `BookingHistorySnapshotModel`, `LocationData`) with generated `.freezed.dart` and `.g.dart` files committed.
- `packages/repositories/` (`package:repositories`) — Firestore/Auth/Cloud Functions repositories returning `FutureEither<T>`, `Provider`/`Provider.family` and `@riverpod` providers/streams, `BookingDTO` (`booking_submission.dart`), and `OrganizationController` (`OrganizationsID`: `elShaddai`, `flamingFire`). Includes `build.yaml` (`provider_name_strip_pattern: ""`).
- `packages/util/` (`package:util`) — `Failure`, `FutureEither`, JSON converters (`@TimestampConverter`, `@CustomDateTimeRangeConverter`, `@LocationDataConverter`, `@RecurrenceConfigurationConverter`, `@EpochMillisecondsDateTimeRangeConverter`), connectivity helpers (`Backend`), `showFailureSnackBar`, user extensions, and custom pickers.

## Shared Package Invariants

- **Imports:** Consumers import package barrels (`package:models/models.dart`, `package:repositories/repositories.dart`, `package:api/api.dart`, `package:constants/constants.dart`, `package:firebase/firebase.dart`, `package:util/util.dart`). Inside packages, use full `package:<pkg>/...` imports (never relative `../` imports) for all new and edited Dart code.
- **Wire formats & DTOs:** Firebase Cloud Functions (`submitBooking`, `setBookingParticipation`, `deleteUserAuth`) and Firestore documents use `camelCase` keys; Zoom OAuth and Zoom REST API payloads (`packages/api/`, `zoomOAuthToken`, `BookingSubmissionZoomOccurrence`) use `snake_case` (`FieldRename.snake`). Keep `packages/api` and `packages/repositories` decoupled from app-local UI state classes and file-picker types.
- **Error boundaries:** Firestore/Auth/Functions repositories catch failures and return `FutureEither<T>` (`Either<Failure, T>`); do not bypass `FutureEither` / `Failure` on repository boundaries.
- **Provider naming:** Follow `<subject>Function`, `<subject>Watcher`, and `<subject>Reader` for Riverpod reads/watches in new and edited Dart code.
- **Consumers:** Flutter apps live in [`../apps/mobile/`](../apps/mobile/AGENTS.md) and [`../apps/web/`](../apps/web/AGENTS.md). See also [apps guide](../apps/AGENTS.md) and [AIDOC.md](../apps/AIDOC.md).
- Keep shared references in [spec](../notes/AI/spec/README.md), research in [idea](../notes/AI/idea/README.md), temporary AI notes in [temp](../notes/AI/temp/README.md), human notes in [notes/HUMAN](../notes/HUMAN/README.md), and local credentials or runtime output out of version control.

## Verification

Run `dart run build_runner build --delete-conflicting-outputs` (when touching generated annotations) and `flutter analyze` inside each modified package, then run `flutter analyze` and affected tests in `apps/mobile` and `apps/web`.
