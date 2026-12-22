# Services and data sources

Everything here is created in `lib/injection_container.dart` and passed in through constructors. For how the pieces work together, see [Architecture](03_architecture.md).

## Services (`lib/core/services/`)

| Service | Job |
|---|---|
| `HiveService` | Opens the Hive boxes and stores raw records. Owns what Clear Cache and sign-out remove |
| `SyncService` | Sends changes, queues them while offline, retries, and keeps refused changes for the user |
| `NetworkChecker` | The only source of connectivity. Checks real internet access, not only Wi-Fi or mobile |
| `GeolocationService` | The device's position, with a ten-second limit and a reason when there is none. Holds the Location Services setting, so all location use must go through it |
| `GeocodeService` | Address to coordinates and back, cached in Hive |
| `PlaceSearchService` | Address suggestions for the map search bar |
| `AnalyticsService` | Applies the stored analytics and crash-reporting choices to Firebase. Both default to on, and no screen changes them |
| `OnboardingService` | Whether the intro and the first-sign-in About page have been seen |

## Hive boxes

| Box | Contents | Clear Cache | Sign out |
|---|---|---|---|
| `users`, `teams`, `tasks` | Server data | Cleared, except the user's own profile | Cleared |
| `settings` | Theme, language, seen flags, task filters | Filters cleared | Kept |
| `sync` | Changes waiting to upload | **Kept** | Cleared after a warning |
| `sync_failed` | Changes the server refused | **Kept** | Cleared |
| `offline_map_regions` | The saved map region | Cleared | Cleared |
| `geocode_cache` | Address lookups | Kept | Cleared |

Hive returns nested maps as `Map<dynamic, dynamic>` after a restart, so records must be read through `HiveService` or `deepCastMap`. Casting them directly works until the app restarts, then fails.

## Sources (`lib/data/sources/`)

| Source | Job |
|---|---|
| `FirebaseSource` | Every Firestore and Auth call. Writes match the clauses in `firebase/firestore.rules`, so change both together |
| `HiveSource` | Typed cache of users, teams and tasks |
| `OfflineMapSource` | Mapbox offline downloads (Android and iOS) |
