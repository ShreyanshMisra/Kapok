# Changelog

All notable changes to Kapok are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

The version line in `app/pubspec.yaml` (`MAJOR.MINOR.PATCH+BUILD`) is the source
of truth; update it in the same PR as the changelog entry.

## [Unreleased]

### Launch crash and reliability fixes — build 1.0.0+7

No Firestore rules change.

**Fixed: the app closed at launch on iOS (build 1.0.0+6)**
- Build 6 was the first one made with Xcode 27. Apps built with the iOS 27 SDK must adopt the UIScene life cycle, or iOS stops them before any Dart code runs. `Info.plist` now declares it, and a test checks that it stays there.

**Offline**
- Queued changes keep retrying until they are uploaded, and when the app is reopened. Before, a phone that had a network but no working internet could stop trying.
- A change queued just as an upload finishes is no longer left waiting.
- The offline banner clears as soon as any check finds the connection back.
- Teams you were removed from, and deleted teams, no longer reappear offline.
- Clear Cache reloads teams, tasks and the offline map right away. Before, the Teams tab stayed empty and the map wasn't saved again.

**Tasks and teams**
- "Mark as Completed" is offered only to people who can edit the task, and to members only once it is In Progress. Before, it always failed for them on pending tasks. The status list hides steps they can't take.
- A Team Leader account that is only a member of a team no longer sees Edit and Delete on that team's tasks, which the server refused anyway.
- Deleting a team also deletes its tasks, and the confirmation says so. They used to stay in the database, visible to admins.

**Sign-up and forms**
- New accounts can skip Create Team or Join Team. Before, someone without a team code couldn't get past that page without restarting the app.
- Names, emails and team codes may have spaces around them, which autofill and pasting often add. A name made only of spaces is refused.
- Form errors on the password reset, profile and team pages are translated.
- A field's error goes away as soon as the text is valid. After a failed submit it stayed.
- An error while signing up or resetting a password is shown once instead of twice.

**Map**
- Searching for an address with a slash, such as "12 1/2 Main St", works.
- Pin images are added again when the map style loads, and retried if one fails. Leaving the map while it loads no longer reports a crash.
- Task details show the map for places on the equator or the prime meridian.

**Other**
- Task cards, map previews and pins show text with emoji correctly. Cutting long text could split an emoji, and the text wasn't drawn.
- Settings and About show the real version and build, such as "1.0.0 (7)".
- Android: Crashlytics Gradle plugin 3.0.8 and Google services plugin 4.6.0, which support the Android Gradle plugin in use.

### Production readiness — build 1.0.0+6

The Firestore rules for this build went live on 2026-12-22. Older builds keep working, except that choosing Admin at sign-up fails.

**Offline**
- Changes made offline survive an app restart. Before, they were silently lost.
- Changes the server refuses are kept. A banner offers Retry and Discard.
- Later changes wait for earlier ones, so an old edit can't overwrite a new one.
- Offline maps on iOS and Android use Mapbox's own storage. The earlier download never reached the map. **Not yet tested on a device.**
- Joining, leaving, removing members, changing roles and deleting teams need a connection. They could go wrong when replayed late.

**Security and privacy**
- Nobody can make themselves an admin, and sign-up no longer offers it. Leaders removing a member can only touch that team on the member's profile.
- Account deletion also removes `mapSnapshots`, and works for accounts with many tasks.
- Signing out deletes downloaded maps. Clear Cache keeps unsent changes.
- Emails are no longer logged. Map areas are no longer uploaded.
- Test account details moved out of the docs.

**Fixed**
- Admins can create tasks, and see all teams (the query needed an index that was never deployed).
- People in several teams appear in each team's member list. Existing accounts were updated on 2026-12-22.
- Editing an In Progress task no longer resets it to Pending, and a task can be unassigned.
- Errors no longer look like success when a save fails. Forms keep what was typed.
- A failed sign-up no longer leaves an account that blocks the email address.
- Task details show the assignee's name instead of an ID.
- Error messages and dates are translated. Missing pages show a message instead of crashing.
- The Location Services switch in Settings works. It did nothing before.
- If startup fails, the app offers a retry instead of a blank screen.

**Under the hood**
- Dependencies are passed through constructors, translations use ARB files, and large pages are split up.
- Removed unused code and four packages: `firebase_storage`, `provider`, `hive` and `path_provider` (Hive is still used through `hive_flutter`).
- `tool/demo_main.dart` runs the app without Firebase.
- CI fails on formatting and analyzer messages, and runs the rules tests.

### Alpha feedback fixes — build 1.0.0+4

- **Dark mode:** blue text, icons and accents use a light blue that's readable on dark backgrounds. All filled buttons and the + button share one light-blue style; snackbars use a brighter blue. Light mode is unchanged.
- **Edit Profile:** the form starts with the user's real name and profession; Save shows a result and closes the page.
- **Delete account:** asks for the password (re-authentication) instead of requiring a sign-in within 5 minutes; fails fast when offline. Firestore rules allow anonymizing a self-created, self-assigned task in one write (deployed 2026-11-28; 3 new rules tests, 71/71 pass).
- **Role / Profession:** the team member ↔ team leader switch moved from Settings to Profile. Permission level is labelled "Role" and specialty "Profession" everywhere; the separate "Team Role" row is gone (team leaders show "Leads this team").
- **Spanish:** ~130 on-screen strings and all task status/priority/category, role and profession names are translated (onboarding included).
- **Language is remembered** between launches (saved with the theme in Hive). Clear Cache now keeps the language, theme, onboarding-seen and first-login flags instead of resetting them. The language-change snackbar is no longer half English.
- **Errors:** users no longer see raw exception text ("DatabaseException: …", Firebase codes); BLoCs show the app message or a generic fallback (`userMessageFor`).
- **Android:** `bundleRelease` fails without the upload key or a `pk.` Mapbox token; the Mapbox token can come from `app/.env`; advertising-ID permissions removed.

### Security & data-handling pass (2026-11-19) — build 1.0.0+3

- **Firestore rules rewritten** (`firebase/firestore.rules`, not yet deployed). Teams, tasks, and member profiles are no longer readable or writable across teams. Team leaders can only manage their own team. Joining requires the invite code, which is now resolved through a new `teamCodes/{code}` collection. Task creation requires team membership. Added server-side rules tests (`firebase/rules_test.py`) and a one-off code backfill (`firebase/backfill_team_codes.py`).
- **Teams:** create/join/delete adapted to the new rules. `updateTeam` writes only editable fields, so a stale cached team no longer drops newly joined members. Changing a member's specialty (`changeMemberRole`) now works (the old rules denied it).
- **Tasks:** loading tasks for non-admins queries only the user's teams (the unfiltered query was always denied and silently fell back to the cache).
- **Sign-out / account deletion:** local cached data (users, teams, tasks, sync queue, offline region metadata, geocode cache) is cleared. Before signing out with unsynced changes, the app tries to sync, then warns that the remaining changes will be discarded. Queued changes are tagged with their owner and never replayed under another account.
- **Sync:** operations rejected permanently (permission-denied, not-found, invalid data) are dropped and reported to Crashlytics instead of blocking the queue forever.
- **Privacy Policy:** discloses Mapbox (map areas, searches, geocoding, default telemetry, and how to opt out) and names the service providers; last updated 2026-11-19.
- **Android:** `allowBackup="false"`, so cached team data isn't backed up to or restored from Google Drive.
- **Misc:** removed the unused `translator` dependency; fixed `BuildContext` use after `await` in role selection, settings, and the sign-out listener; `pubspec.lock` is now tracked.

### QA pass & store-readiness review (2026-10-24)

- **Tasks:** deleting a task now reaches Firestore (the transaction read the team *after* writing, which Firestore rejects). Offline/failed deletes queued as `delete_task_and_update_team` are now replayed by `SyncService` (previously dropped). The address shown on Create Task is now saved. The Edit Task and Create Task assignee dropdowns no longer break the form's layout (`isExpanded: true`). Unassigned tasks read "Assigned to none".
- **Teams:** leaving a team's page restores the app-wide task list (it had narrowed the shared `TaskBloc` to one team). Team task rows show priority stars once.
- **Map:** pins persist through offline-tile progress and refresh after task create/edit/delete. If location is denied, the map falls back to a default center instead of showing an error.
- **Account deletion:** requires a sign-in within the last 5 minutes *before* any data is touched (prevents half-deleted accounts). The leader guard now checks `isActive` (it queried a non-existent `active` field). Closed teams the user led are skipped. A refused deletion keeps the user's data on screen.
- **Web:** Crashlytics is skipped (no web support). The map canvas resizes with its container. The Create Task form uses `PointerInterceptor` (new dependency `pointer_interceptor`) so taps don't move the pin. Duplicate FAB hero tags fixed.
- **iOS:** iPhone only (`TARGETED_DEVICE_FAMILY = 1`). Run `pod install` before the next build.
- **Legal:** Privacy Policy and Terms contact set to `kapok@afairresolution.com`, last updated 2026-10-24; removed the inaccurate in-app analytics opt-out claim. Old drafts in `app/assets/docs/` are marked superseded (not bundled).
- **Firestore rules (repo only, not deployed):** owner-only `mapSnapshots/{userId}` rule.
- **Content:** Emma W. added to Acknowledgements (between Darrell M. and Sha B.); onboarding no longer mentions due dates; "~N KB cached locally" localized.
- **Docs:** all `docs/` files, READMEs, and the store-readiness evaluation re-verified against the code.

### iOS build 1.0.0+2 (2026-10-05)

- Resolved App Store Connect ITMS-90683: geolocator's "always" location API is compiled out via `BYPASS_PERMISSION_LOCATION_ALWAYS` (Podfile `post_install`), and an accurate `NSLocationAlwaysAndWhenInUseUsageDescription` is kept as a safeguard. Build number bumped for re-upload.

### Beta pre-flight (2026-10-05)

- **Dependencies:** removed unused `permission_handler`, `flutter_local_notifications`, `app_links`, `url_launcher`, `cached_network_image`, `flutter_spinkit`, `pdf`. Upgraded all remaining packages to latest compatible versions (Firebase iOS SDK 12.19, Mapbox 11.31 / `mapbox_maps_flutter` 2.31).
- **iOS:** deployment target 14.0 → 15.0 (Firebase iOS SDK 12 minimum); added `PrivacyInfo.xcprivacy`; `ITSAppUsesNonExemptEncryption=false` (skips export-compliance prompt per upload); `UIRequiresFullScreen` so the portrait-only iPad build passes validation.
- **Android:** release builds sign with the upload key from `android/key.properties` (template: `key.properties.example`); fixed the `key.properties` path used for `MAPBOX_ACCESS_TOKEN`; removed unused `FOREGROUND_SERVICE`, `POST_NOTIFICATIONS`, `VIBRATE`, and external-storage permissions.
- **Firestore rules:** non-leader members may remove themselves from a team's `memberIds` — previously Leave Team and Delete Account were denied for regular members. Repo rules re-synced with the live ruleset first (it carried console-only clauses for leadership transfer and leader/admin `teamId` clearing). Deployed to `build-kapok` and verified with the Rules test API.
- **App identifier:** final ID is `com.afairresolution.kapok` (matches the App Store Connect record — Apple ID `6807118290`, SKU `kapok-afairresolution`). iOS, macOS, Android `applicationId`/`namespace`, and Kotlin package updated.
- **Firebase apps:** registered iOS + Android apps for `com.afairresolution.kapok` in `build-kapok` (iOS `1:673387486415:ios:da00b9b173e27a85e9ebba`, Android `1:673387486415:android:c2f6a79597cc74b6e9ebba`); `firebase_options.dart` and `app/firebase.json` point at them. Config files are local-only (gitignored). Legacy `com.example.*` and interim `org.afairresolution.*` app records are unused.
- **iOS signing:** Runner target uses automatic signing with team A Fair Resolution, LLC (`9M48UX3QW7`).
- **iOS launch screen:** replaced the transparent placeholder `LaunchImage` with the Kapok icon (160pt) on the existing brand-blue background, matching the Android splash.
- **Firebase packages capped** below the FlutterFire releases that require Flutter ≥ 3.38 (`FlutterSceneLifeCycleDelegate`): core 4.5.0, auth 6.2.0, Firestore 6.1.3, Firebase iOS SDK 12.9. Lift after a Flutter SDK upgrade.
- **Task list:** cards show team and assignee *names* prominently with the raw ID as muted secondary text; names for teams/users outside the local cache (e.g. admins) are fetched once from Firestore. Deleted accounts display "Deleted user".
- **About:** copyright year 2006 → 2026.
- **Fixes:** `ConnectivityResult` switch made forward-compatible (new `satellite` value broke compilation); stale `map_bloc_test` expectations + hanging tearDown; removed inaccurate "end-to-end encrypted" claim from About.
- **CI:** pinned Flutter 3.35.4, creates `.env` from template, format check is advisory.

### Added

- Acknowledgements page linked from About → Technology, listing project leaders, inspirations, and contributors (EN + ES).
- "Do not enter any person's name in the task" PII reminder below the Create Task button.
- Always-visible horizontal scrollbar on the Profile permissions table so off-screen columns are obvious on small devices.
- Store-readiness evaluation in `docs/15_store_readiness_evaluation.md`.
- Critical-path unit tests covering enums (`UserRole`, `TaskPriority`, `TaskStatus`, `TaskCategory`), `UserModel`, the `Logger`, and EN/ES localization completeness.
- `integration_test/` scaffold with a smoke test and a README explaining how to run against the Firebase emulator suite.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) running format check, analyze, and tests on pushes and PRs to `main` and `test`.
- `CHANGELOG.md` (this file).
- Privacy Policy + Terms of Use drafts in `lib/core/constants/`, surfaced in Settings via a new full-page `LegalDocumentPage` (replaces the old "content will be implemented here" stub dialogs). Marked clearly as drafts pending legal review.
- Account deletion: typed-confirmation flow in Settings that anonymizes the user's authored / assigned tasks (`createdBy` / `assignedTo` → `deleted_user`), removes them from team `memberIds`, deletes the Firestore user doc, clears the Hive cache, and deletes the Firebase Auth user. Blocks deletion with a clear error if the user still leads an active team.
- `flutter_native_splash` configured for Android using `AppColors.primary` (#013576) and `assets/images/kapok_icon.png`. iOS keeps its custom `LaunchScreen.storyboard`.
- README in `app/` documenting the new Firebase config + Mapbox token setup steps.

### Changed

- Replaced 10 unguarded `print()` calls in `lib/main.dart` with the existing `Logger` so startup messages are stripped from release console output.
- Standardized iOS deployment target to **14.0** across `Runner.xcodeproj` and `Podfile` (was inconsistent: some configs at 13.0, others at 15.6).
- Renamed iOS bundle ID and Android `applicationId`/`namespace` from `com.example.kapok*` to `org.afairresolution.kapok` (later finalized as `com.afairresolution.kapok`). Kotlin `MainActivity` package relocated to the matching path. **Mobile Firebase Auth/Firestore will fail at runtime until the apps are re-registered in Firebase Console under the new identifiers — see the banner comment at the top of `lib/firebase_options.dart`.**
- Android Mapbox token is now injected via Gradle `manifestPlaceholders` from (in order) `app/android/key.properties`, `MAPBOX_ACCESS_TOKEN` env var, or `gradle.properties`. The literal `YOUR_MAPBOX_ACCESS_TOKEN` placeholder is gone.
- `.gitignore` now explicitly covers `GoogleService-Info.plist`, `google-services.json`, `key.properties`, and Android keystores. The iOS Firebase plist has been removed from the git index (still on disk locally); future developers download their own from Firebase Console per the README.

### Fixed

- `lib/core/services/network_checker.dart` no longer references the removed `ConnectivityResult.satellite`, which had been preventing `test/features/map/map_bloc_test.dart` from compiling.

### Removed

- Dead duplicate `lib/kapok_app.dart` (the live app uses `lib/app/kapok_app.dart`). Removed the only `avoid_print` lint hit in production code.

## [1.0.0] – Initial private build

The first end-to-end build of Kapok. Functionality summary:

- Email/password authentication via Firebase Auth, with optional anonymous mode for first-run onboarding.
- Role-based access control: `admin`, `teamLeader`, `teamMember`.
- Team lifecycle: create, join via code, view members, transfer leadership, leave, delete.
- Task lifecycle: create with location + priority + category, assign, edit, mark complete, delete.
- Mapbox-powered map with task pins, geocoding, reverse geocoding, and offline tile caching.
- Offline-first Hive cache layered under Firestore for tasks and teams.
- English + Spanish localization throughout.
- Crashlytics + Firebase Analytics (privacy-controlled).
- About page with mission, icon story, key features, technology, and legal sections.

[Unreleased]: https://github.com/ShreyanshMisra/Kapok/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/ShreyanshMisra/Kapok/releases/tag/v1.0.0
