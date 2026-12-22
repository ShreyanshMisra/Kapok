# 003: Let the Mapbox SDK store offline maps

**Status:** accepted in 1.0.0+5; needs a test on a device before release

## Context

The map has to work without a signal. Earlier builds downloaded map tiles one at a time into Hive and showed a progress bar. The map view never read that data, so the offline map was blank unless the SDK happened to have cached the area.

## Decision

`OfflineMapSource` uses Mapbox's `OfflineManager` for the style and `TileStore` for the tiles. The map view reads from the same store.

- One region is kept, about 3 miles around the user or the last searched address.
- Tiles stop at zoom 16, the most detailed street data Mapbox has. The map enlarges them beyond that.
- Signing out, deleting the account and Clear Cache delete the region.
- Web doesn't offer offline maps, because Mapbox GL JS has no equivalent.

## Consequences

- Mapbox handles expiry, resuming and its own limits.
- Tile downloads count towards the Mapbox account's usage.
- Only one area is available at a time. Preparing for a deployment elsewhere means searching for that area while online.
- Tests can't cover this without a device.
