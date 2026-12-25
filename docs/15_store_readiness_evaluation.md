# Kapok – App Store & Google Play Readiness Evaluation

**Updated:** 2026-12-24 · **Next build:** `1.0.0+7` (`app/pubspec.yaml`) · **Plan:** iOS first, then Android

This is the only place release status is kept. Update it when something changes.

## Status

| Area | State |
| --- | --- |
| iOS identifiers, signing, privacy manifest | Done |
| Launch on iOS | Build 1.0.0+6 closes at launch, so don't promote it. Fixed in 1.0.0+7 and checked in the iOS 27.3 simulator. **Still to check on a real iPhone** |
| Launch on Android | **Not checked.** The 1.0.0+7 bundle builds and is signed. Read the pre-launch report in Play Console before inviting testers |
| Firestore rules | Done. The current rules went live on 2026-12-22 |
| Admin role | Done. Nobody can choose Admin; it is granted in the Firebase console |
| Test accounts | Change or delete them before release |
| Offline maps | **Blocker.** Rewritten in 1.0.0+6 and never run on a device |
| Privacy Policy and Terms | **Blocker.** Need legal review and a public URL. See also the deletion gap in [ADR-004](adr/004-account-deletion.md) |
| Store listing | **Blocker.** Screenshots, description and privacy answers not started |
| Android signing | Done. Release bundles are built with `key.properties` and go to Play testing |
| `teamIds` backfill | Done. Run on 2026-12-22, 20 profiles updated |
| Separate development project | Not created. Debug builds use production |
| Account deletion, location denied, export compliance | Done |
| Tests | Unit and repository tests pass. Rules pass 87 of 87 cases in the emulator (2026-12-24), which also runs in CI |

## 1. Methodology (2026-10-24 review)

- File-level inspection of `ios/Runner/Info.plist`, `PrivacyInfo.xcprivacy`, `GoogleService-Info.plist` (bundle ID only), `Runner.xcodeproj/project.pbxproj`, `Podfile`, `AppDelegate.swift`, the app icon set, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `google-services.json` (package names only), `settings.gradle.kts`, and Flutter's default SDK levels.
- Policy-relevant code paths: account deletion, location handling, legal text, debug/test UI reachability, release logging, bundled assets.
- Verified the location-denied fix in the web build (storage cleared, geolocation denied).
- `flutter analyze` (no errors or warnings) and `flutter test` (all pass).
- **Not done in that review:** an Android release build. Release bundles have been built since.

## 2. Remaining Items Before Submission

### iOS (now)

1. **Host the Privacy Policy and Terms of Service** at stable public URLs (same text as `lib/core/constants/privacy_policy.dart` / `terms_of_service.dart`, after legal review). Enter them in App Store Connect, plus a **support URL**.
2. **Change or delete the test accounts.**
3. **Run `pod install`** before the next build (plugins were added and removed).
4. **App Privacy answers** in App Store Connect must match `PrivacyInfo.xcprivacy`: Email, Name, User ID, Precise Location, Other User Content (app functionality, linked); Product Interaction (analytics, linked); Crash Data (not linked); no tracking. Also include third-party SDK collection: the Mapbox SDK sends de-identified location and usage telemetry by default (users can opt out from the map's (i) button), and address searches go to Mapbox's geocoding API. Decide with counsel whether to declare **Search History** and Mapbox's **Coarse Location / Product Interaction (analytics, not linked)**. The Play Data Safety form needs the same answers.
5. **Reviewer account**: a dedicated Team Member account in a test team, plus a note that deleting an account asks for the password, and team leaders must transfer leadership or close their team first.
6. **Screenshots** for the iPhone 6.9"/6.7" class (no iPad, since the app is iPhone-only).

### Android (after iOS)

1. Done: upload keystore and `app/android/key.properties`.
2. Confirm on a phone that maps load in the release build.
3. Enroll in Play App Signing; upload to **internal testing** first.
4. Data safety form, content rating, target audience, privacy policy URL, feature graphic and screenshots.
5. Done in 1.0.0+4: `bundleRelease` fails when `key.properties` or a `pk.` Mapbox token is missing.

## 3. Fixed in the 2026-10-24 Review

| Issue | Impact | Fix |
| --- | --- | --- |
| Location denied + no cached region → Map tab showed only an error screen | Likely rejection (guideline 5.1.1: apps must work without optional permissions; reviewers deny location) | `MapRepositoryImpl` falls back to the default center; `MapBloc`'s periodic movement check treats "no position" as "not moved" |
| Account deletion deleted Firestore data before `authUser.delete()`, which fails with `requires-recent-login` after ~5 min | Half-deleted accounts: data gone, login still works | Recent-sign-in check runs before any writes |
| Leader guard queried a non-existent `active` field | Leaders could delete their accounts and orphan teams | Uses `isActive` (missing = active) |
| Closed teams the user led were included in the membership batch | Firestore rules reject a leader removing themselves, so the whole deletion failed | Those teams are skipped |
| Settings reset all BLoCs before deletion | A refused deletion left empty lists and a stuck map | Resets happen only after a successful deletion (via `KapokApp`'s auth listener) |
| Privacy policy promised an in-app analytics opt-out that doesn't exist | Policy/app mismatch | Sentence removed |
| Legal contact was a placeholder | Incomplete metadata | `kapok@afairresolution.com` |

## 4. Verified OK

- **iOS**: bundle ID consistent across configs and Firebase plist; deployment target 15.0 in project and Podfile; `TARGETED_DEVICE_FAMILY = 1`; portrait only; location usage strings present (while-in-use only; the Podfile sets geolocator's `BYPASS_PERMISSION_LOCATION_ALWAYS` so the "always" API is compiled out, and the `NSLocationAlwaysAndWhenInUseUsageDescription` string is kept as a safeguard after ITMS-90683); `ITSAppUsesNonExemptEncryption = false`; no `UIBackgroundModes`; 1024px icon has no alpha; privacy manifest bundled in Resources.
- **Android**: production application ID/namespace; `google-services.json` includes the production package; foreground location only (`ACCESS_FINE`/`COARSE`), no background location; GPS feature optional; target API 36 meets Play's current requirement; Mapbox token injected via manifest placeholder.
- **Both**: in-app account deletion; email/password auth only (no Sign in with Apple requirement); the unfinished `/analytics` page is not reachable from the UI; the logger prints only in debug builds; bundled `.env` contains only the public token; the superseded drafts in `app/assets/docs/` are **not** bundled.

## 5. Open Risks & Notes

- **UIScene lifecycle**: required for apps built with the iOS 27 SDK, and adopted in 1.0.0+7 through `Info.plist`. Flutter documents this for 3.38 and later; Kapok is on 3.35.4. Plan the upgrade to 3.41 or later, which also lifts the FlutterFire caps. See [Development notes](12_development_notes.md#ios-scene-life-cycle).
- **User-generated content (guideline 1.2)**: tasks are user-written but only visible inside invite-code teams. Low risk; be ready to explain moderation (leaders can delete tasks and remove members).
- **Analytics events**: only Firebase's automatic events are collected. Disclosures cover them.

## 6. Store Metadata Checklist

### Apple App Store Connect
- App icon (1024×1024, no alpha): done in the asset catalog
- iPhone screenshots (≥3, ideally 5)
- Category (Productivity or Utilities), age rating questionnaire (expect 4+; declare user-generated content honestly)
- App Privacy answers (see §2)
- Promotional text (≤170), description (≤4000), keywords (≤100), support URL, privacy policy URL, copyright line

### Google Play Console
- Icon 512×512, feature graphic 1024×500, 2–8 phone screenshots
- Short (80) and full (4000) descriptions
- Data safety form, IARC content rating, target audience (not child-directed)
- Privacy policy URL (required before any testing track)

## 7. Accessibility & Localization

- Do a VoiceOver/TalkBack smoke test of sign-in → home → create task
- Check Dynamic Type at large sizes, especially Spanish on narrow layouts
- `test/core/localization/app_localizations_completeness_test.dart` ensures every English key has a Spanish translation. The legal text is English only.

## 8. Tests & CI

`flutter test` covers the offline queue, repositories, models, BLoCs, filters, error text and translations. CI also runs the security rules tests. Not covered: native maps, notifications of refused changes on a device, and complete flows on a phone.

## 9. Per-Release Checklist

- [ ] Bump `version` in `pubspec.yaml` and add a `CHANGELOG.md` entry
- [ ] CI is green
- [ ] Rules deployed first, if they changed
- [ ] Offline maps and an offline task checked on a real phone
- [ ] Open the build in a simulator running the newest iOS, and on a real iPhone, **before** uploading. Check Play Console's pre-launch report for Android
- [ ] Update screenshots/metadata if the UI changed
- [ ] TestFlight / Play internal testing for ≥48 hours, then promote
- [ ] Watch Crashlytics for 72 hours; tag the release commit

## 10. References

- Apple App Store Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Google Play Developer Program Policies: https://play.google.com/about/developer-content-policy/
- Play Console Data Safety: https://support.google.com/googleplay/android-developer/answer/10787469
- Flutter deployment docs: https://docs.flutter.dev/deployment
- Firebase API key restrictions: https://firebase.google.com/docs/projects/api-keys
