# Development Notes

## Prerequisites

- Flutter 3.35.4 (stable), the version CI and store builds use
- Dart SDK ^3.9.2
- Xcode 27 for iOS store builds
- Firebase CLI (for Firebase setup)
- Mapbox account (for access token)
- Xcode (for iOS development)
- Android Studio (for Android development)

## Environment Setup

### 1. Clone and Install Dependencies

```bash
cd app
flutter pub get
```

### 2. Environment Variables

Create `app/.env` from the template:

```bash
cd app
cp .env.example .env
```

```
MAPBOX_ACCESS_TOKEN=pk.your_public_token
MAPBOX_STYLE_ID=mapbox/streets-v11
```

The Mapbox **public** token (`pk.*`) is required for map functionality. `.env` is gitignored but bundled into the app as an asset, so never put a secret (`sk.*`) token in it.

### 3. Firebase configuration

`lib/firebase_options.dart` points at `build-kapok`. Download `GoogleService-Info.plist` (iOS) and `google-services.json` (Android) for that project from the Firebase console. See `app/README.md` for where they go.

### 4. Environments

| | Demo | Emulator | Production |
|---|---|---|---|
| Backend | In memory, `tool/demo_main.dart` | Local Firestore | `build-kapok` |
| Use for | UI work, clicking through the app | Security rules tests | Releases |
| Sign in with | `leader@demo.test` and others listed in the file | Not needed | Real accounts |
| Risk | None | None | **Real users' data** |

`flutter run` without `-t tool/demo_main.dart` uses production, in debug builds too. There is no separate development project yet. Creating one, for example `build-kapok-dev`, and choosing it with a build flavor is the recommended next step. Whoever owns the Firebase account has to create it.

### 5. Code generation

```bash
dart run build_runner build --delete-conflicting-outputs   # after changing a model
flutter gen-l10n                                           # after changing lib/l10n/*.arb
```

## Running the App

### Debug Mode

```bash
flutter run
```

### Release Mode

```bash
flutter run --release
```

### Specific Platform

```bash
flutter run -d chrome          # Web (development/QA only)
flutter run -d ios              # iOS Simulator (iPhone only)
flutter run -d android          # Android Emulator
flutter run -d <device_id>      # Specific device
```

### Clicking through the app in a browser

```bash
flutter run -d chrome -t tool/demo_main.dart
```

This uses the in-memory backend, so nothing reaches Firebase. For automation, build it once and serve the files:

```bash
flutter build web --profile -t tool/demo_main.dart
python3 -m http.server 8788 --directory build/web
```

With Playwright or similar, click by coordinates and type with the keyboard. Don't turn on Flutter's semantics and then type into the email field: the engine throws and the app stops responding. The first click after the page loads is sometimes ignored.

### List Available Devices

```bash
flutter devices
```

## Testing

### Run All Tests

```bash
flutter test
```

### Run Specific Test File

```bash
flutter test test/features/map/map_bloc_test.dart
```

### Run with Coverage

```bash
flutter test --coverage
```

## Building

### Android App Bundle (Play Store)

Requires `app/android/key.properties` (gitignored). Start from the template: `cp app/android/key.properties.example app/android/key.properties`

```properties
storeFile=/absolute/path/outside/repo/kapok-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
MAPBOX_ACCESS_TOKEN=pk....
```

Create the upload keystore once and back it up somewhere safe (losing it means asking Google to reset the upload key):

```bash
keytool -genkey -v -keystore ~/keys/kapok-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

```bash
flutter build appbundle --release
```

The build stops if `key.properties` or a `pk.` Mapbox token is missing. Enroll in Play App Signing when uploading the first bundle. The first Gradle build downloads several GB.

### Android APK (side-loading/testing)

```bash
flutter build apk --release
```

### iOS (App Store)

```bash
cd app/ios && pod install && cd ..   # after any plugin change (e.g. pointer_interceptor)
flutter build ipa --release          # or archive from Xcode
```

#### iOS scene life cycle

Apps built with the iOS 27 SDK (Xcode 27) must adopt UIScene, or iOS stops them at launch, before Dart and Crashlytics start. Build 1.0.0+6 failed this way. The `UIApplicationSceneManifest` in `Info.plist` adopts it with Flutter's `FlutterSceneDelegate`, and `test/ios/info_plist_test.dart` checks it.

Flutter documents this for 3.38 and later. On 3.35.4 the engine supports it, but plugins don't receive scene events. No current plugin needs them; links that open the app, or push notifications, would. When upgrading to Flutter 3.41 or later, follow the [migration guide](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate) and lift the Firebase caps.

A build that compiles can still fail like this, so open it before uploading:

```bash
xcodebuild -downloadPlatform iOS                 # once, about 8 GB
flutter run -d <simulator> -t tool/demo_main.dart
```

Bump `version:` in `pubspec.yaml` (e.g. `1.0.0+3`) before each upload. The build number must increase for every App Store Connect / Play upload.

### Web

```bash
flutter build web --release
```

For how the code is organized, see [Architecture](03_architecture.md).

## Common Development Tasks

### Adding a New Feature

1. Create feature directory: `lib/features/{feature}/`
2. Add BLoC files: `bloc/{feature}_bloc.dart`, `_event.dart`, `_state.dart`
3. Add pages: `pages/{feature}_page.dart`
4. Register the BLoC in `injection_container.dart` and provide it in `kapok_app.dart`
5. Add route in `router.dart`

### Adding a New Model

1. Create model in `lib/data/models/{model}_model.dart`
2. Add `@JsonSerializable()` annotation
3. Run `dart run build_runner build`
4. Add Firestore methods (`fromFirestore`, `toFirestore`)

### Adding a New Service

Take dependencies through the constructor and register the service in `injection_container.dart`. Don't add static instances: tests replace dependencies through constructors.

### Adding text

1. Add the string to `lib/l10n/app_en.arb` and `lib/l10n/app_es.arb`
2. Run `flutter gen-l10n`
3. Use it with `AppLocalizations.of(context).yourKey`

A test fails if a key is missing from either language.

### Adding an error message

Add a value to `AppErrorCode`, then its text in both ARB files and `error_message.dart`.

## Known Constraints

### Platform-Specific

- **Web**: `InternetAddress.lookup` not available; assumes connectivity means internet access
- **iOS**: Requires location permission prompt customization in Info.plist
- **Android**: Requires location permissions in AndroidManifest.xml

### Feature Limitations

| Feature | Limitation |
|---------|------------|
| Push Notifications | Deferred; infrastructure not implemented |
| Profile Pictures | Upload not implemented |
| Privacy Policy / Terms of Service | Full drafts in `lib/core/constants/`, pending legal review; need a hosted URL for the store listings |
| Analytics events | Only Firebase's automatic events are collected |
| Analytics page | `/analytics` works but nothing links to it, and its text is English only |
| Offline maps on web | Not possible with Mapbox GL JS |

### Client decisions

These were chosen with the client. Ask before changing them:

- Priority is shown with stars, never color. Open tasks have blue pins and completed ones grey.
- The theme that follows the phone is called "Default".
- The first sign-in opens the About page.
- Due dates are stored but not shown.
- Settings has no notification, analytics, export or sync sections.
- The app is iPhone only.
- The order of names on the Acknowledgements page.

Earlier changes are recorded in `CHANGELOG.md` and `improvements/prior/implementation-history.md`.

## Debugging Tips

### Logs

`Logger` prints in debug builds only. Use the method for the area, such as `Logger.sync('...', error: e)`. Log IDs and errors, never names, emails or task text.

### BLoC Debugging

Add `BlocObserver` for logging state changes:

```dart
Bloc.observer = MyBlocObserver();
```

## Dependencies Update

```bash
flutter pub upgrade
flutter pub outdated
```

## Clean Build

```bash
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## Performance Profiling

```bash
flutter run --profile
```

Use DevTools: `flutter pub global activate devtools`

## Firestore Rules Deployment

Rules can be edited in the Firebase console, so the live ones can differ from `firebase/firestore.rules`. Deploying without checking could undo someone's change.

1. Copy the published rules from **Firebase console → Firestore → Rules** for `build-kapok` into a file outside the repository.
2. Compare: `diff --strip-trailing-cr live.rules firebase/firestore.rules`. Merge anything that exists only live.
3. Test: `python3 firebase/rules_test.py`. This checks the file through the Firebase Rules API without touching the database, and needs `firebase login`.
4. Deploy: `firebase deploy --only firestore:rules`.
5. Record the date in `docs/15_store_readiness_evaluation.md`.

CI runs the same tests against the Firestore emulator. To do that locally you need Java 21:

```bash
firebase emulators:exec --only firestore --project demo-kapok "python3 firebase/rules_test.py --emulator"
```

The current rules went live on 2026-12-22. Builds up to 1.0.0+5 still work with them, except that choosing Admin at sign-up fails.

### Security model

- A team's data (the team doc, its tasks, and its members' profiles) is readable only by that team's members/leader and by admins.
- Invite codes live in `teamCodes/{code}` → `{teamId}`. Anyone signed in can `get` a code; nobody can list them. Creating a team writes the team and its code doc in one batch (`FirebaseSource.createTeam`); the rules reject a team whose code isn't reserved for it.
- Joining (`TeamRepository.joinTeam`) writes `users/{uid}.joinCode` and `teams/{id}.memberIds += uid` in one batch. The rules accept the join only if `joinCode` equals the team's code, the team is active, and it has at most 50 members.
- Leader powers apply only to the team the user leads (`teams/{id}.leaderId`).
- Teams created before `teamCodes` existed are backfilled when their leader next loads their teams (`FirebaseSource.ensureTeamCodeIndexed`), or all at once with `python3 firebase/backfill_team_codes.py --apply`.
- `python3 firebase/backfill_team_ids.py` fills in `teamIds` for people in several teams. Without `--apply` it only reports.
- Nobody can make themselves an admin.

## CI

`.github/workflows/ci.yml` runs on pushes and pull requests to `main` and `test`. It fails on unformatted code, any analyzer message, outdated generated strings, a failing test, or a failing rules test.

Store builds are made locally (see **Building**). There is no release pipeline yet.
