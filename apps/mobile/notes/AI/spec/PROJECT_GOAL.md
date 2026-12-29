---
status: current
summary: Product scope and responsibilities of the Flutter mobile client in the El-Shaddai architecture.
read_when: changing mobile user flows or the boundary between apps/mobile and backend services
---

# Product and mobile frontend scope (`apps/mobile`)

## Role & Objective

`apps/mobile` (`package:mobile`) is the primary Android and iOS mobile client for the El-Shaddai 24/7 Prayer Altar platform, serving intercessors, watchmen, watch leaders, observers, and administrators across multiple organizations (`elShaddai` — EL Shaddai PA, and `flamingFire` — Flaming Fire KOG). Users browse prayer-watch schedules, create or edit recurring and Zoom-linked bookings, join or leave prayer watches, read community posts, receive push/local notifications, manage profiles, and (for admins) manage roles and review participation history.

Follow the [mobile app guide](../../../AGENTS.md), the [apps guide](../../../../AGENTS.md), and the [root project guide](../../../../../AGENTS.md) for system ownership.

## Core Tech Stack

- **Frontend:** Flutter (Dart `^3.8.0`), Material 3 dark theme (`MaterialTheme.darkScheme()` and Inter `textTheme` from `package:constants`).
  - **Target platforms:** Android and iOS primary (portrait-locked via `SystemChrome.setPreferredOrientations`; launcher icons configured for Android and iOS; Firebase App Check enabled for Android/iOS/macOS; default Flutter desktop/web stub folders are present but not primary targets).
  - **State management:** `flutter_riverpod` (`^3.0.0-dev.17`), `riverpod_annotation` (`^4.0.7`), `riverpod_generator` (`^4.0.9`) with `build.yaml` (`provider_name_strip_pattern: ""`).
  - **Routing:** `go_router` (`^17.3.0`) with typed `@TypedGoRoute` code generation via `go_router_builder` (`^4.5.3`).
  - **Serialization & models:** `freezed` (`^4.0.3`), `freezed_annotation` (`^3.0.0`), `json_serializable` (`^6.15.2`), `json_annotation` (`^4.12.0`).
  - **Formatting / localization:** `intl` (`^0.20.2`) for date/time formatting; no `flutter_localizations` or `l10n.yaml` configured.
  - **Mobile UI & device capabilities:** `syncfusion_flutter_calendar`, `syncfusion_flutter_datepicker`, `google_maps_flutter`, `google_places_flutter`, `webview_flutter`, `flutter_local_notifications`, `permission_handler`, `showcaseview`, `image_picker`, `share_plus`, `glassmorphism`, `flutter_animate`, `shimmer`.
- **State, API, and Backend Services:**
  - **Shared internal packages:** `packages/{api,constants,firebase,models,repositories,util}` via path dependencies.
  - **Firebase (`el-shadd`):** `firebase_core`, `firebase_auth` (email, Google, Apple sign-in), `cloud_firestore`, `cloud_functions` (`asia-southeast1`), `firebase_messaging` (FCM), `firebase_crashlytics`, `firebase_app_check`.
  - **Zoom integration:** PKCE helper (`lib/api/pkce_utils.dart`), `webview_flutter` OAuth flow, and `packages/api` (`Dio` + `CustomInterceptor`) for Zoom meetings.
  - **Local persistence:** `shared_preferences` (active organization via `OrganizationController` and local `SettingsState.instance` singleton).

## System Architecture & Data Flow

1. **Startup & connectivity gate (`lib/main.dart`):** Initializes bindings, portrait orientation, `SettingsState`, Firebase, App Check, Google Sign-In, FCM background handler, and internet connectivity (`Backend.checkInternetAccess()`), wrapping the app in `ProviderScope(child: MobileApp())` or `NoInternetScreen`.
2. **Auth & organization context:** `authControllerProvider` / `authStateChangeProvider` / `userProvider` manage session state and redirect unauthenticated users to `LoginRoute`; `organizationControllerProvider` supplies the active `OrganizationsID` (`elShaddai` or `flamingFire`) to organization-scoped repositories.
3. **Read path:** Feature providers subscribe to organization-scoped Firestore streams (`packages/repositories`) and transform `AsyncValue<T>` for UI widgets.
4. **Authoritative write paths:**
   - **Booking create/update:** UI collects validated `BookingState`, creates Zoom meeting occurrences when needed via `packages/api`, maps to `BookingDTO`, and submits to the `submitBooking` Cloud Function (`asia-southeast1`) with a `requestId` for idempotency and conflict validation. Bookings may overlap only when both have **Allow overlap prayers** (`allowsClash`) on; new bookings start with it on. The flag is only a permission: lists and details mark a booking as overlapping from its times (`bookingOverlapsProvider`), and the form names overlapping bookings as the host picks a time (`bookingFormOverlapsProvider`).
   - **Participation join/leave:** UI calls `ParticipantRepository` -> `setBookingParticipation` Cloud Function (`asia-southeast1`) with a `requestId`; the function atomically updates `participant/{bookingId}`, appends `participationEvents`, updates `participationSummaries`, and writes an idempotency receipt.
   - **Repository errors:** Repositories return `FutureEither<T>` (`Either<Failure, T>`); controllers unwrap results and surface failures through `showFailureSnackBar`.

## Core Frontend Features (`lib/features/`)

- `auth/` — Login, registration, Google/Apple sign-in, Zoom PKCE OAuth (`zoom_auth_controller`).
- `home/` — Main landing hub, organization switcher, quick links, and navigation entrypoints.
- `booking/` — Creating, editing, viewing, copying (`booking_clipboard`), and managing single/recurring location, Zoom, or hybrid prayer-watch bookings.
- `calendar/` — Monthly/daily calendar views of organization prayer watches.
- `participant/` — Joining and leaving bookings with optimistic/submitted status synced to `setBookingParticipation`.
- `post/` — Intercessors community feed and post creation.
- `profile/` — User profile viewing and editing (including avatar compression and visibility toggle).
- `notifications/` — Push notification handling, FCM token sync, and local notification scheduling.
- `settings/` — Local preferences (`SettingsState.instance`), contact/about screens, and account settings.
- `tip/` — Onboarding showcase walkthroughs (`showcaseview`).
- `user_management/` — Admin role management, account administration, and admin booking/participation history (`participation_history_screen.dart`).

## Developer Directives

- Design for Android and iOS portrait form factors across compact and large screen heights; prioritize responsive layouts, safe keyboard avoidance, and clean state management for asynchronous data fetching and mutations.
- Keep heavy processing and privileged operations in Cloud Functions (`functions/`); keep callable/Firestore contracts consistent and never embed privileged credentials or service secrets in the Flutter client.
- Preserve intentional authorization, visibility, and multi-tenant organization boundaries defined by `firestore.rules` and `functions/`.
