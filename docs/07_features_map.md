# Map

## Map tab (`lib/features/map/pages/map_page.dart`)

- **Opening position**: the last camera position, then the user's location, then the saved region, then UMass Amherst (`MapboxConstants`). The map works without location permission.
- **Pins**: blue for open tasks, grey for completed. Stars show priority. Tapping a pin opens a preview with **Open Task**.
- **Search**: finds an address through the Mapbox Geocoding API and moves the map and the offline region there.
- **Location button**: moves to the user, or explains why it can't.
- **Filter**: status and priority. A badge shows how many filters are active.
- **View Cache**: opens `MapCachePage`, which shows the saved region and can download it again.

Pins come from `TaskBloc`, so they always match the Tasks tab. `MapBloc` handles only the camera and the offline region.

## Offline maps (Android and iOS)

One region of about 3 miles (4.8 km) around the user, or around the last searched address, is kept on the device. It covers zoom 13 to 16, the most detailed street tiles Mapbox has. Closer zooms reuse those tiles.

- `MapBloc` checks every five minutes and downloads again once the user has moved half a mile, or if the download failed or was deleted.
- `OfflineMapSource` downloads the style and tiles into the Mapbox SDK's own store, which is where the map view reads when offline.
- Signing out, deleting the account and Clear Cache delete the downloaded maps, because they show where the user has been. After Clear Cache, the area around the user is downloaded again.

Web has no offline maps: Mapbox GL JS can't store regions. The reasoning is in [ADR-003](adr/003-mapbox-offline-maps.md).

Offline maps have not been tested on a device since they were rewritten in 1.0.0+6. Test them before release: download, turn on airplane mode, restart the app and pan around.

## Web and mobile

`MapboxMapView` picks the implementation, and both controllers implement `MapController` (`models/map_controller.dart`).

| | Mobile | Web |
|---|---|---|
| Map | `mapbox_maps_flutter` | Mapbox GL JS 3.4.0, loaded at runtime |
| Pins | Native annotations | Flutter widgets placed with `projectToScreen` |
| File | `mobile/mapbox_mobile_controller.dart` | `web/mapbox_web_controller.dart` |

On web, any Flutter widget over the map that takes taps needs a `PointerInterceptor`. Without it the click also reaches the map. The create-task form is the main case.

The mobile controller uses a few deprecated Mapbox calls. Their replacements order taps differently, so switching needs a device to test on.
