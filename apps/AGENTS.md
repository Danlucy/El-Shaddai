# Flutter Apps Guide

Follow the [working rules for all agents](../AGENTS.md#working-rules-for-all-agents), verification, documentation, and reporting instructions in the root guide. Project skills live in `../.agents/skills/` and `../.agents/plugins/flutter-skills/skills/`.

## Owned Applications

- **Mobile app (`apps/mobile/`, Dart package `mobile`):** Follow the [mobile app guide](mobile/AGENTS.md). Uses `package:mobile/...` imports, typed `go_router_builder` routes, portrait-only phone layout, FCM + local notifications, Firebase App Check, and in-app `webview_flutter` Zoom PKCE OAuth.
- **Web app (`apps/web/`, Dart package `website`):** Follow the [web app guide](web/AGENTS.md). Uses `package:website/...` imports (never confuse the `web` folder name with the `website` package name), declarative `GoRouter` + `StatefulShellRoute.indexedStack`, `responsive_framework`, and `zoomOAuthToken` callable transport.
- **Legacy artifact:** `apps/main.dart` is a commented-out historical entrypoint and is not used by either active app.

## Shared Boundaries & Conventions

- Shared domain models, Firestore/Auth/Functions repositories, Zoom API clients, Firebase providers, constants/theme, and utilities live in [`../packages/`](../packages/AGENTS.md) and are imported via barrel exports (`package:models/models.dart`, `package:repositories/repositories.dart`, `package:api/api.dart`, `package:constants/constants.dart`, `package:firebase/firebase.dart`, `package:util/util.dart`).
- Duplication between `apps/mobile` and `apps/web` (app-local controllers, screens, and widgets) is intentional. Implement dual-app features inside each app using its local routing and UI conventions rather than extracting app-specific code into `packages/*` unless explicitly asked.
- Both apps declare `build.yaml` with `riverpod_generator` option `provider_name_strip_pattern: ""` to preserve existing generated `*NotifierProvider` names.
- Existing reference [AIDOC.md](AIDOC.md) documents established El-Shaddai patterns (Material 3 dark `MaterialTheme.darkScheme()`, Inter `textTheme`, `context.colors`, `.withOpac()`, `GlassContainer`, `FutureEither`, `showFailureSnackBar`, `SettingsState.instance` singleton, and manual auth/user providers). Mandatory full package imports (`package:mobile/...` in `apps/mobile` and `package:website/...` in `apps/web`) and Riverpod variable naming (`<subject>Function` / `<subject>Watcher` / `<subject>Reader`) in each app's `notes/AI/spec/` take precedence for all new and edited Dart code.
- Legacy `apps/PLAN-*.md` files remain in place for ongoing continuity. Author new specifications and plans in the owning app's `notes/AI/spec/` (or root `../notes/AI/spec/` for cross-component work) with required 5-line YAML frontmatter.
- Keep shared references in [spec](../notes/AI/spec/README.md), research in [idea](../notes/AI/idea/README.md), temporary AI notes in [temp](../notes/AI/temp/README.md), human notes in [notes/HUMAN](../notes/HUMAN/README.md), and local credentials or runtime output out of version control.
- Run targeted verification (`flutter analyze`, `dart run build_runner build --delete-conflicting-outputs`, and `flutter test`) inside each modified app's directory before checking cross-component integrations.
