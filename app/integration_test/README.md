# Integration tests

Tests that run on a device or emulator, for what `app/test/` can't cover:
native plugins such as Mapbox, geolocation and Crashlytics.

```bash
cd app
flutter devices                                                  # find the ID
flutter test integration_test/app_smoke_test.dart -d <device-id>
```

`app_smoke_test.dart` only checks that localized UI renders on the device. It
doesn't start Firebase. CI doesn't run this folder.

Don't sign in to `build-kapok` from a test: it is the production project. The
app has no switch for the Firebase emulators yet. Until it does, use the
in-memory backend in `tool/demo_main.dart` as the starting point for flows.

Flows worth covering on a device first:

1. Download the map area, go offline, and confirm the map still renders.
2. Create a task offline, reconnect, and confirm it uploads.
3. Tap task pins on the native map.
