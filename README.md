# Nullwake: Extraction

**Project owner:** Aisha Ismail Farid  
**Status:** Playable local development build

Enter. Discover. Survive. Escape.

Nullwake is a Roblox survival and extraction game. Meridian Array is a six-minute expedition for one or more players on the same server. Recover contested salvage, synchronize three relays to unlock the artifact vault, and decide whether to take the safer route to either open gate or chase the survey bonus at the designated gate.

![Survey Bunker and expedition HUD](screenshots/survey-bunker.jpg)

## Play in Studio

Open `Nullwake.rbxl` and press F5. Choose **Queue expedition** or use the staging portal. On keyboard, hold E at crystals, relays, artifacts and extraction controls. For local multiplayer, use **Test → Server & Clients** and queue from each client. The lobby profile, locker, and artifact inventory show the current session's progression.

Studio uses in-memory progression. Player profiles in a live experience are intended to use Roblox DataStore. The cloud path requires private test validation.

## Project layout

- `Nullwake.rbxl` contains the playable Studio build.
- `src/` contains the Luau runtime and editable world construction scripts.
- `branding/` contains original artwork and its source.
- `backups/` preserves earlier playable builds and the original Place1.
- `screenshots/` contains Studio captures.

The project uses Roblox Studio, Luau, and Git. See [Game Design](GAME_DESIGN.md), [Architecture](ARCHITECTURE.md), [Test Record](TESTING.md), and [Development Plan](DEVELOPMENT_PLAN.md). The roadmap includes party modes, cross-server matchmaking, training, audio and wider device testing.

## Training deck

In the lobby, click **Guide → Start training**. Recover the practice sample, then use the extraction terminal. Choose **Return to lobby** to leave early. Training carries no progression rewards.

## Multiplayer queues
Select **Mode** to cycle through Solo, Duo and Squad. Open **Party** to invite another operator in your server. The party leader queues the group. Duo and Squad matchmaking fill open spots with available operators from the same server.

The cyan Crew Dispatch area points players to the mode and party controls. The amber Field Training area points players to the guide and practice deck.

Expeditions rotate between Meridian Array and Glacier Relay. The lobby displays the current destination.
