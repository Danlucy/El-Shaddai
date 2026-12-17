---
status: current
summary: Required variable names for provider notifier reads, reactive watches, and one-time state reads in apps/mobile.
read_when: adding or changing a provider or naming a variable that reads or watches one in apps/mobile
---

# Riverpod provider naming conventions

In application code, name each variable bound to a provider read or watch with the provider's subject and the suffix for that operation.

| Provider access | Required variable name | Example |
| --- | --- | --- |
| Read a notifier with `ref.read(provider.notifier)` or `container.read(provider.notifier)` | `<subject>Function` | `final bookingFunction = ref.read(bookingControllerProvider.notifier);` |
| Watch state reactively with `ref.watch(provider)` | `<subject>Watcher` | `final authWatcher = ref.watch(authControllerProvider);` |
| Read state once with `ref.read(provider)` or `container.read(provider)` | `<subject>Reader` | `final bookingReader = container.read(bookingControllerProvider);` |

Keep the `Watcher` suffix when extracting a value from a watched provider, as in `final currentUserWatcher = ref.watch(userProvider).value;`.
