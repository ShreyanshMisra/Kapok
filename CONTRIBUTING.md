# Contributing

## Setup

Follow [Getting Started](README.md#getting-started). Use Flutter 3.35.4, the version CI and store builds use.

## Environments

| | Command (in `app/`) | Backend |
|---|---|---|
| **Demo** | `flutter run -t tool/demo_main.dart` | Sample data in memory |
| **Production** | `flutter run` | The live `build-kapok` project, in debug builds too |
| **Rules tests** | See [development notes](docs/12_development_notes.md#firestore-rules-deployment) | Rules API or local emulator |

Use the demo for everything that doesn't need the real backend. In production, delete what you create.

## Making a change

1. Branch from `main`.
2. Before pushing, run in `app/`:

   ```bash
   dart format lib test integration_test tool
   flutter analyze --fatal-infos
   flutter test
   ```

3. Add a line to `CHANGELOG.md` if users or maintainers would notice the change.
4. Open a pull request. CI has to pass.

## What to know first

- **Text** goes in both ARB files. Users never see exception messages.
- **Firestore writes** have to match a clause in `firebase/firestore.rules`. Change both together, and add a case to `firebase/rules_test.py`.
- **Offline changes** go through `SyncService`. Read [ADR-002](docs/adr/002-offline-write-queue.md) before adding one.
- **Look and behavior** were agreed with the client. Check [client decisions](docs/12_development_notes.md#client-decisions) and ask before changing them.
- **Secrets** stay out of the repository, which is public. That includes test account passwords.
