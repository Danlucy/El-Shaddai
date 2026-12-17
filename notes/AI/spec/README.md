---
status: current
summary: Shared catalog of repository-wide technical specifications, conventions, and architecture references.
read_when: planning cross-component work or looking up repository-wide specifications
---

# Repository specifications

Store technical references, architecture and workflow documentation, project goals, setup guides, specifications, implementation plans, implementation previews, and acceptance criteria covering the whole repository or multiple components here. Component-specific specs belong in that component's `notes/AI/spec/` folder.

Use `YYYY-MM-DD-short-topic.md` filenames for new artifacts; existing documents keep their filenames. For plans, record draft/approved status, scope, affected components, expected behavior, and validation. Link related [ideas](../idea/README.md). Saving a spec does not approve implementation. See [artifact routing](../../../AGENTS.md#ai-markdown-artifacts).

## Technical documentation index

- [Documentation catalog conventions](documentation-catalog.md) — `[current]` Read when creating, moving, reclassifying, or retiring project documentation.

## Component guides and spec catalogs

- [Apps guide](../../../apps/AGENTS.md) — Shared rules across `apps/mobile` and `apps/web`.
- [Shared packages guide](../../../packages/AGENTS.md) — Ownership and conventions for `packages/{api,constants,firebase,models,repositories,util}`.
- [Mobile app specifications](../../../apps/mobile/notes/AI/spec/README.md) — Product scope, Flutter conventions, and Riverpod naming for `apps/mobile` (`package:mobile`).
- [Web app specifications](../../../apps/web/notes/AI/spec/README.md) — Product scope, Flutter conventions, and Riverpod naming for `apps/web` (`package:website`).

## Existing legacy repository references (`apps/`)

These established documents predate the `notes/AI/` catalog and are retained in place for continuity:

- [El-Shaddai coding conventions](../../../apps/AIDOC.md) — `[current]` Read for established styling, theming, Freezed, Firestore, and legacy patterns across `apps/*` and `packages/*` (note: mandatory full package imports and Riverpod variable naming in `notes/AI/spec/` take precedence for new/edited code).
- [Admin user activity tracking plan](../../../apps/PLAN-admin-user-activity-tracking.md) — `[in-progress]` Read when working on `setBookingParticipation`, participation history models/repositories, or admin booking history views.
- [Secure backend functions and rules plan](../../../apps/PLAN-secure-backend-functions-and-rules.md) — `[draft]` Read when hardening `deleteUserAuth`, `backfillEmailsToFirestore`, `firestore.rules`, or secret hygiene.
- [Booking reminder push notifications plan](../../../apps/PLAN-booking-reminder-push-notifications.md) — `[draft]` Read when designing scheduled FCM booking reminders and mobile opt-out settings.
- [Correctness bug sweep plan](../../../apps/PLAN-correctness-bug-sweep.md) — `[draft]` Read when addressing tracked auth, UI, and data-integrity bug fixes.
- [Web user management screen plan](../../../apps/PLAN-web-user-management-screen.md) — `[draft]` Read when adding the `/user-management` screen and route to `apps/web`.
