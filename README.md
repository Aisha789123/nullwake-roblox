# Nullwake: Extraction

Roblox PvE extraction for Solo, Duo and Squad. Fight drones, collect Wisps and decide how long the haul is worth risking.

![Nullwake: Extraction cover](branding/BlasterWispThumbnail.png)

## First expedition

1. Open `Nullwake.rbxl` in Studio and enter Play. Choose **Play Solo** in the lobby.
2. Follow **FIRST SALVAGE**, or press **Q** to scan. Hold the displayed **Recover** prompt near loot. **Fire** with the mouse, touch button or right trigger. **Dash** forward with Shift, the touch button or B.
3. Stay for the relay vault and its guaranteed Rare-or-better Wisp Core, or extract when the gates open after 30 seconds. Greed increases the value of cargo you bring back. Overload arrives after two minutes.
4. Hold **Extract** at an open gate. The result names secured or lost loot. Select **Queue again** to return on the other map.

Both expeditions last three minutes. The Meridian reactor and the Glacier whiteout create different routes through the same core loop. **Guide** offers optional practice.

## Lobby

- **Wisps** lets you equip a follower or fuse copies. The **Wisp Index** shows 20 discoverable species and tracks Shiny variants. The **Hall of Wisps** showcases the rarest finds in the server.
- **Locker** offers six cosmetic blaster skins earned with credits, levels or a complete Index.
- **Daily** displays three rotating-day goals and the seven-day login streak. **Party** groups friends before the leader enters Duo or Squad.

## Project files

- `src/` contains the Luau runtime and world scripts. `NullwakeConfig` contains the main tuning values.
- `branding/` contains original artwork. `render_blaster_wisp.py` reproduces the new exports.
- `TESTING.md` records verified behavior. `ASSET_CREDITS.md` lists reused sound assets.
- `backups/` preserves older playable builds.

See [Game Design](GAME_DESIGN.md), [Architecture](ARCHITECTURE.md) and [Changelog](CHANGELOG.md).
