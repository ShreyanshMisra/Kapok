# Project structure

```
app/
├── lib/
│   ├── app/            Root widget, routes, home tabs, About and legal pages
│   ├── core/           Shared code: enums, errors, services, theme, widgets
│   ├── data/           Models, repositories, sources
│   ├── features/       One folder per feature: bloc/, pages/, widgets/
│   ├── l10n/           English and Spanish strings (ARB)
│   ├── injection_container.dart
│   └── main.dart
├── test/               Unit and repository tests, same layout as lib/
├── integration_test/   On-device tests
└── tool/demo_main.dart The app with an in-memory backend
firebase/               Rules, indexes, rules tests, one-off backfills
docs/                   These documents, and adr/ for decisions
```

## Generated files

Commit these, and regenerate them instead of editing:

| Files | From | Command (in `app/`) |
|---|---|---|
| `lib/data/models/*.g.dart` | `@JsonSerializable` models | `dart run build_runner build --delete-conflicting-outputs` |
| `lib/core/localization/generated/` | `lib/l10n/*.arb` | `flutter gen-l10n` |

## Files that aren't in Git

| File | Purpose |
|---|---|
| `app/.env` | Public Mapbox token. It is bundled into the app, so never put a secret in it |
| `app/ios/Runner/GoogleService-Info.plist` | Firebase config for iOS |
| `app/android/app/google-services.json` | Firebase config for Android |
| `app/android/key.properties` and the keystore | Android release signing |

`.gitignore` excludes all `*.json`, so a new JSON file that belongs in the repo needs `git add -f`.

`app/linux`, `app/macos` and `app/windows` are Flutter's templates. Kapok doesn't support those platforms.

`firebase/storage.rules` denies everything. Kapok doesn't use Cloud Storage, and the file keeps it closed.
