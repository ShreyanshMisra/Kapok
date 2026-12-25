# Kapok

Flutter app in `app/`, Firestore rules in `firebase/`. Run Flutter commands from `app/`.

## Checks

- `flutter analyze --fatal-infos`, `dart format lib test integration_test tool` and `flutter test`. CI fails on any analyzer message or unformatted file.
- Run the tests for what you changed. Run the full suite once at the end.
- To see a change on screen, use the `verify` skill (`.claude/skills/verify/SKILL.md`).

## Things the code doesn't show

- Plain `flutter run` uses the live `build-kapok` database, in debug builds too. Use `-t tool/demo_main.dart`, which replaces Firebase with an in-memory backend.
- The repository is public. Passwords, test accounts included, stay out of it and out of commit messages.
- The deployed Firestore rules can differ from `firebase/firestore.rules`, because people edit them in the console. Compare before deploying (`docs/12_development_notes.md`), and deploy rules before the app build that needs them.
- Colors, wording and feature choices were agreed with the client. `docs/12_development_notes.md` → Client decisions lists the ones that look like mistakes. Ask before changing how anything looks or behaves.
- `.gitignore` excludes `*.json`. A new JSON file needs `git add -f`.

## Traps

- Hive returns nested maps as `Map<dynamic, dynamic>` after a restart. Read records through `HiveService` or `deepCastMap`, because a direct cast passes every test that doesn't reopen the box.
- A Firestore write has to match a clause in the rules. Change `FirebaseSource`, the rules and `firebase/rules_test.py` together.
- Queued offline changes outlive app updates. `SyncOperation.fromStored` has to keep reading old names.
- Firebase packages are capped in `pubspec.yaml` because newer ones need Flutter 3.38.
- Release status belongs only in `docs/15_store_readiness_evaluation.md`. It went out of date when several files repeated it.
