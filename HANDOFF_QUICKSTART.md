# Handoff quickstart

Kapok helps volunteer disaster-response teams share tasks on a map, with or without a signal. It is a Flutter app for iPhone and Android, with Firebase and Mapbox behind it. There is no server code.

## See it running

Install Flutter 3.35.4, then:

```bash
cd app
cp .env.example .env      # add a public Mapbox token (pk.…) for maps
flutter pub get
flutter run -d chrome -t tool/demo_main.dart
```

Sign in as `leader@demo.test` with any password of six or more characters. This uses sample data. Plain `flutter run` uses the **live** database.

## What you need access to

| Service | What it's for |
|---|---|
| GitHub: `ShreyanshMisra/Kapok` | Code. The repository is public |
| Firebase: `build-kapok` | Accounts, data, crash reports |
| Mapbox | Maps. Usage is billed to this account |
| Apple Developer: team `9M48UX3QW7` | iPhone releases |
| Google Play Console | Android releases. Not set up yet |
| kapok@afairresolution.com | Support and legal contact in the app |

Hand over passwords and signing keys through a password manager, never in this repository. Losing the Android upload key means asking Google to reset it.

## Before the first release

[Store readiness](docs/15_store_readiness_evaluation.md) has the current list. The order matters:

1. Change or delete the test accounts.
2. Test on a real iPhone, including offline maps.
3. Get the Privacy Policy and Terms reviewed and hosted.
4. Upload the build and submit it.

## Where to look

| To… | Read |
|---|---|
| Change the code | [CONTRIBUTING](CONTRIBUTING.md), then [Architecture](docs/03_architecture.md) |
| Publish a release | [Handoff](docs/13_handoff_documentation.md) |
| Change who can see or edit what | [Rules deployment](docs/12_development_notes.md#firestore-rules-deployment) |
| Understand a design choice | [Decisions](docs/adr/README.md) |
| Help someone use the app | [User manual](docs/14_user_manual.md) |
