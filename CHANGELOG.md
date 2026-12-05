# Changelog

## Local expedition milestone

Created the staging deck and Meridian Array. Added shared expedition queue, crystal and artifact recovery, three relays, reactor pulses, two extraction points, results and rewards, profile summaries, and the Ion Trail locker item. Raised extraction prompts to eye level after playtest feedback.

## Meridian Array survey update

Added amber salvage, the Survey Bunker, named vault artifacts, extraction contracts and randomized expedition conditions. The HUD displays the current condition, contract progress and time until extraction.

## Artifact collection

Added the lobby artifact inventory and per-type profile counts. The inventory updates on extraction and also tracks completed survey contracts.

## Training deck

Added an interactive two-step lobby tutorial with sample recovery, practice extraction, and an early return button.

## Server rankings

Added a lobby ranking of the top three players currently on the server by their best banked haul. Total extractions break score ties.

## Profile storage resilience

Added bounded retries, duplicate protection for retried saves, and a lobby recovery screen for unsuccessful profile loads.

## Parties and mode queues
Added party invitations, acceptance, decline and leaving, plus Solo, Duo and Squad matchmaking with in-server team fill.

## Signal repeaters
Added two optional calibration stations with a timed cooperative challenge and an extraction-only reward.

## Operations wing
Added crew dispatch and field training areas with distinct lighting, floor markings and signage. The lobby console scrolls when vertical space is limited.

## Glacier Relay
Added a second playable map with ice shelter routes, salvage, a cryogenic hazard and map rotation.

## Objective waypoints
Added world markers that point to unsynchronized relays, unlocked vault artifacts and the open extraction gates, with a star on the contract gate. The HUD now states the next step: sync relays, recover an artifact, or extract. Relays carry a Synchronized attribute so clients can see which ones are still open.

## Expedition feedback and first-round guidance
Added floating cargo rewards, a brief camera response to damaging pulses and extraction feedback. The lobby points new operators to Field Training and their first expedition explains the relay markers.

## Extraction gate closures
During the final minute the HUD announces which gate will close. That gate closes with 30 seconds remaining. The designated contract gate stays available until the expedition ends.

## Expedition navigation
Added a priority waypoint, distance and off-screen turn cue, hazard boundary lighting and physical gate approach lights that match the extraction state.

## Expedition results
Added a centered result card for successful and failed runs, an itemized artifact list, relay contribution and direct replay.

## Team recovery
Added a 15-second revive window after a lethal expedition hazard for players with a standing teammate. A timed-out player drops a bag that a living teammate can claim once. The result card recognizes revives.

## Map conditions
Added Meridian power outages, Glacier whiteouts and alternate Glacier relay positions. The whiteout slows exposed travel and shelters remove the penalty.

## Null Drone
Added an artifact-tracking patrol drone with scan warning, pursuit, shelter counterplay and a temporary EMP shutdown on Meridian Array.

## Progression
Added 50 XP for the first successful extraction each UTC day, a free field scanner with cooldown and a cosmetic Glacier ribbon at level 3.

## Meridian vault race
Meridian deploys faster and runs for three minutes. Nearby salvage supports early extraction, while the timed vault offers the Flux Compass plus two alternate relics. The crew gallery displays a successfully banked favorite to other players on the same server.

### 2026-12-04 — Expedition queue
- Keep the main deployment button and queue status above the lobby pages, including the Locker.
- Show the actual team wait, active-round wait, countdown and rejected requests. Separate joining and cancelling so repeated joins cannot cancel a queue entry.
Meridian marks the first nearby landing crystal, explains how cargo is secured, and leads into the choice between an open gate and the vault. Failure results identify lost cargo and artifacts.
Meridian gives an optional 25-credit repeater detour, marked after the first pickup and paid on extraction.
The vault names its relics and their value. The Compass has a distinct needle and Queue again remains fixed under the scrollable result.
Glacier points to nearby starting salvage and explains the choice between recovery and the relay route.
Meridian repeaters offer one team choice per expedition: an extraction credit bonus or a forty-second reveal of amber samples in the Survey Bunker.
Glacier marks the closest shelter in a whiteout, identifies the exposed vault route, and gives relay synchronization its own interaction key.
The vault opening, relic recovery and extraction each have distinct feedback. Glacier relics use the same recognizable shapes as the collection.
Selecting a mode immediately after closing results now applies before a rapid queue request.
Added server-validated Null Blaster shots and an expedition dash.
Added Scout Drones and a Vault Warden to both maps, with timed reinforcements, laser warnings and recoverable cargo.
Added 20 original collectible Wisps, drone and guaranteed vault Cores, extraction hatches and lobby followers.
Simplified both maps to three-minute rounds, a thirty-second gate warmup, relay-only vault opening and a compact expedition HUD.
Added three daily goals, a login streak, and a guaranteed Rare-or-better Wisp reward on day seven.
Added three first-expedition tips, a hit marker and a lobby motif. Drone shots now stay aimed at the warned position so players can evade.
Day seven now reveals the login Wisp in the lobby after the reward is saved.
The lobby Wisp Index tracks all 20 species and Shiny discoveries.
The lobby showcases rare Wisps, and matching copies can fuse into an upgraded Wisp.
Six cosmetic palettes are available in the Locker through credits, levels or a complete Wisp Index.
Added fast Swarmers, a crowned Elite with a guaranteed Core, and short kill combos that increase dropped cargo.
Staying longer increases extraction cargo up to ×1.50. At two minutes, Overload adds reinforcements, a red tint and an alarm.
Larger touch targets, comfortable spacing and controller access to the Wisp Index.
Added separate audio cues for drone defeat, Core pickup and hatch rarities, and an Overload loop.
Drone warnings and shot effects reuse beam parts. Round cleanup releases the drone pool.
Refreshed the player guide and current design, and added original Blaster and Wisp artwork.
Each map offers a shootable supply cache along the safe approach while the first gate warms up.
The HUD shows the first gate countdown and points out the optional nearby shootable cache.
Relays can be synchronized up close or charged from a clear line of sight with two shots.
Results keep secured Wisp names and lost Core counts visible after the hatch banner.
Relay sync now shows how many are left and the objective keeps the count visible while the vault is locked.
Overload places one reinforcement near the final exit, making late extraction an active decision.
The touch Dash button counts down its actual server cooldown.
Cache hits now announce the cargo and point to the named pickup.
Damaged drones now show close-range health, so players know whether to finish a fight or leave.
Training now offers an optional blaster target and a safe place to try Dash.
The HUD now confirms when a timed dash evades a drone laser.
Nearby Wisp Cores now get a readable marker without overriding the late extraction priority.
The expedition HUD previews the Greed-adjusted cargo value once a bonus is available.
The Locker now explains a locked skin or confirms the equipped one.
Undiscovered Index entries now give a short hint about where to find their Cores.
Gamepad focus now moves directly between Play and the collection, and B closes collection panels in the lobby.
The loot scanner now prioritizes dropped drone and supply cargo so players can recover a fight's reward.
Gamepad focus enters the Wisp grid, reaches fuse actions and recovers after the collection redraws.
Touch Fire and Dash now stay a readable distance above the native Jump button.
