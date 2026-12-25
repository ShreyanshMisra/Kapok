---
name: verify
description: Run Kapok in a browser with sample data and check a change on screen. Use after changing anything a user can see, or when asked to run, click through or screenshot the app.
---

The demo build replaces Firebase with an in-memory backend, so nothing reaches Firebase. The app's cache, settings and queued changes stay in the browser, so clear the site's data when a check needs a clean start. Don't sign in to a normal build to check something: it uses the live database.

The build needs `app/.env`, which git ignores. If it is missing, copy `app/.env.example` to it.

From `app/`:

```bash
flutter build web --profile -t tool/demo_main.dart
python3 -m http.server 8788 --bind 127.0.0.1 --directory build/web   # in the background
```

Open `http://localhost:8788` at about 420×900. Sign in as `leader@demo.test`, `member@demo.test` or `admin@demo.test` with any password of six or more characters. The member is in two teams. Creating a task with "refuse" in the title shows a change the server rejects.

- Click by coordinates and type with the keyboard. Flutter draws to a canvas, so there are no elements to select. Turning on its semantics and typing into the email field makes the app stop responding.
- The first click after loading is sometimes ignored.
- The map waits for the location prompt. In Playwright, call `grantPermissions(['geolocation'])` and `setGeolocation` first.
- After rebuilding, unregister the service worker and clear its caches, or the old build loads.
- Claude in Chrome has timed out taking screenshots of this app. Playwright works.

Look at the change in dark mode and in Spanish too (Profile → Settings), since text is longer and colors differ.

Not covered by the web build: native map pins, offline maps and crash reporting. Say so when a change touches them.

Afterwards stop the server and delete `.playwright-mcp/`.
