---
status: current
summary: Product scope and responsibilities of the Flutter web client in the El-Shaddai architecture.
read_when: changing web user flows or the boundary between apps/web and backend services
---

# Product and web frontend scope (`apps/web`)

## Role & Objective

`apps/web` (`package:website`) is the Flutter Web client for the El-Shaddai 24/7 Prayer Altar platform, deployed to Firebase Hosting (`apps/web/build/web`, project `el-shadd`). It serves intercessors, watchmen, watch leaders, observers, and administrators across multiple organizations (`elShaddai` — EL Shaddai PA, and `flamingFire` — Flaming Fire KOG), enabling browser-based prayer-watch scheduling, calendar browsing, Zoom-linked booking creation/editing, participation joining/leaving, profile management, and settings across mobile, tablet, and desktop web viewports.

Follow the [web app guide](../../../AGENTS.md), the [apps guide](../../../../AGENTS.md), and the [root project guide](../../../../../AGENTS.md) for system ownership.

## Core Tech Stack

- **Frontend:** Flutter Web (Dart `^3.8.0`), Material 3 dark theme (`MaterialTheme.darkScheme()`, Inter `textTheme` from `package:constants`, plus local `FunFont` font asset).
  - **Target platforms:** Web primary (Firebase Hosting SPA rewrite `** -> /index.html` serving `apps/web/build/web`; CI builds with `flutter build web --release --target=lib/main.dart` on Flutter `3.44.6`; default Flutter native stub folders exist in the package directory but are not deployment targets).
  - **Responsiveness:** `responsive_framework` (`^1.5.1`) with `MOBILE` (≤450), `TABLET` (≤800), `DESKTOP` (≤1920), and `4K` breakpoints, `MaxWidthBox(maxWidth: 3000)`, `ResponsiveScaledBox`, and custom hover widgets (`HoverBorderContainer`).
  - **State management:** `flutter_riverpod` (`^3.0.0-dev.17`), `riverpod_annotation` (`^4.0.7`), `riverpod_generator` (`^4.0.9`) with `build.yaml` (`provider_name_strip_pattern: ""`).
  - **Routing:** Declarative `go_router` (`16.0.0`) with `StatefulShellRoute.indexedStack` (`ScaffoldWithNavBar` shell) and modal `CustomTransitionPage` sub-routes.
  - **Serialization & models:** `freezed` (`^4.0.3`), `freezed_annotation` (`^3.0.0`), `json_serializable` (`^6.15.2`), `json_annotation` (`^4.12.0`).
  - **Formatting / localization:** `intl` (`^0.20.2`) for date/time formatting; no `flutter_localizations` or `l10n.yaml` configured.
  - **Web UI packages:** `syncfusion_flutter_calendar`, `flutter_svg`, `google_fonts`, `glassmorphism`, `flutter_animate`, `shimmer`, `simple_gradient_text`, `flutter_gradient_animation_text`, `image_picker`, `share_plus`, `url_launcher`.
- **State, API, and Backend Services:**
  - **Shared internal packages:** `packages/{api,constants,firebase,models,repositories,util}` via path dependencies.
  - **Firebase (`el-shadd`):** `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `cloud_functions` (`asia-southeast1`), Firebase Hosting.
  - **Zoom integration:** PKCE helper (`lib/api/pkce_utils.dart`), `flutter_web_auth_2`, and `packages/api` (`zoom_token_transport.dart` -> authenticated `zoomOAuthToken` callable in `asia-southeast1` to avoid browser CORS blocks).

## System Architecture & Data Flow

1. **Startup & connectivity gate (`lib/main.dart`):** Initializes Flutter bindings, Firebase (`DefaultFirebaseOptions.currentPlatform`), and Firebase reachability (`Backend.checkFirebaseAvailability()`), switching between `ProviderScope(child: WebApp())` and `ConnectivityErrorScreen` (with bounded auto-retry).
2. **Auth & organization context:** `authControllerProvider` / `authStateChangeProvider` / `userProvider` manage session state (login presented via `login_dialog.dart`); `organizationControllerProvider` supplies the active `OrganizationsID` (`elShaddai` or `flamingFire`) to organization-scoped repositories.
3. **Read path:** Feature providers observe organization-scoped Firestore streams (`packages/repositories`) and expose `AsyncValue<T>` to shell tabs and modal booking dialogs.
4. **Authoritative write paths:**
   - **Booking create/update:** UI collects validated `BookingState`, creates Zoom meetings via `packages/api` (with web token exchange via `zoomOAuthToken`), maps to `BookingDTO`, and submits to `submitBooking` (`asia-southeast1`) with a `requestId` for idempotency and conflict validation. Bookings may overlap only when both have **Allow overlap prayers** (`allowsClash`) on; new bookings start with it on. The flag is only a permission: lists and details mark a booking as overlapping from its times (`bookingOverlapsProvider`), and the form names overlapping bookings as the host picks a time (`bookingFormOverlapsProvider`).
   - **Participation join/leave:** UI calls `ParticipantRepository` -> `setBookingParticipation` (`asia-southeast1`) with a `requestId`; the Cloud Function transactionally updates `participant/{bookingId}` and records admin-only participation history.
   - **Repository errors:** Repositories return `FutureEither<T>` (`Either<Failure, T>`); controllers unwrap results and surface failures through `showFailureSnackBar`.

## Core Frontend Features (`lib/features/`)

- `auth/` — Web sign-in dialog (`login_dialog.dart`), registration, and Zoom OAuth flows.
- `home/` — Landing/home experience and shell navigation entrypoints.
- `booking/` — Monthly/daily calendar widgets, booking detail/daily dialogs, and creating/editing single, recurring, location, Zoom, or hybrid prayer-watch bookings.
- `participant/` — Joining and leaving bookings synced with `setBookingParticipation`.
- `profile/` — Viewing and editing user profile information and visibility.
- `settings/` — Organization switching and web client settings.
- `user_management/` — User management controller and provider (web UI screen and route tracked in `apps/PLAN-web-user-management-screen.md`; admin history UI deferred on web).

## Developer Directives

- Design for responsive browser form factors (mobile web, tablet, desktop, and 4K) with accessible mouse, hover, focus, and keyboard interaction and clean async state management.
- Keep heavy processing and privileged operations in Cloud Functions (`functions/`); keep callable/Firestore contracts consistent and never embed privileged credentials or service secrets in the Flutter web bundle.
- Preserve intentional authorization, visibility, and multi-tenant organization boundaries defined by `firestore.rules` and `functions/`.
