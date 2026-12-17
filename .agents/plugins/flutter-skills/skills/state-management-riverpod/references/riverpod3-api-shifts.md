# Riverpod 3.x API shifts and tutorials' mistakes

## What older tutorials get wrong

| Thing | Status in 3.x |
|---|---|
| `StateProvider` | Banned. A mutable global with extra steps; a `Notifier` expresses the same intent honestly. |
| `StateNotifierProvider` | Legacy. `Notifier` + `NotifierProvider` is the idiom. |
| `ChangeNotifierProvider` (Riverpod) | Legacy. Use `Notifier`/`AsyncNotifier`. (`package:provider`'s `ChangeNotifier` is a different stack — see the SKILL appendix.) |
| Legacy providers' home | Moved to `package:flutter_riverpod/legacy.dart`. Importing that file is a CI-failing grep. |
| `Notifier` / `AsyncNotifier` | The idiom for anything with methods — a `Notifier` **is** the ViewModel. |
| "Notifiers are recreated on every rebuild" | **False** — reverted before stable. Notifiers are preserved across rebuilds. Do not restructure around the myth. |
| `overrideValue` | Does not exist. The method is **`overrideWithValue`** (and `overrideWith` for a builder). |
| `autoDispose` interface clones (`AutoDisposeRef`, `AutoDisposeNotifier`) | Removed as separate types; `autoDispose` behaviour still exists. Migrating spelling is cosmetic. |

## Codegen (`@riverpod`): optional, opt-in

For a handful of hand-written providers, codegen buys inferred types and argument-typed families at the cost of a `build_runner` round-trip, a generated-file review surface, and a second dialect. It is worth it when a codebase leans on families and inferred provider types at scale; skip it when a few plain declarations are readable with zero tooling.

One asymmetry that bites: **`autoDispose` defaults to `false` for hand-written providers and `true` under codegen.** If you mix the two, be explicit. If you use codegen, adopt it consistently and run it through `run-codegen` / `codegen-and-toolchain`.

## Retry behaviour

Riverpod 3 retries failing providers by default (exponential backoff, bounded). For an app whose provider failures are real, local bugs (a corrupt DB, a missing file) rather than transient network blips, retrying just hides the failure behind a spinner. Disable it where failure should be loud:

```dart
ProviderScope(
  retry: (retryCount, error) => null, // null disables; tune per app
  overrides: [/* ... */],
  child: const App(),
);
```

An app *with* a network may want the default backoff for network-backed providers and `null` for local ones. Decide deliberately; do not leave it to default without a reason.

## Logging provider failures

Riverpod 3 rethrows provider failures wrapped in a `ProviderException`. **Unwrap it before logging** — logging the wrapper records `ProviderException` on every entry and destroys the diagnostic signal. Log the underlying cause and stack.

## Lint config

- Keep `missing_provider_scope` enabled (no `ProviderScope` means every read throws on first use). Turn `riverpod_syntax_error` off unless you use `@riverpod` codegen — it references generator internals and is dead config otherwise.
