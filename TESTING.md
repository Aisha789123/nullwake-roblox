# Studio test record

## Passed
- Single-client Play spawned the player on the staging deck and rendered the lobby console and expedition HUD.
- A lobby client queue request started the countdown. In the updated build, the staging portal prompt also queued the player through keyboard input.
- Keyboard prompts recovered a crystal for 8 cargo, synchronized three relays and unlocked a 35-cargo artifact.
- The North Gate opened after the warm-up. The initial floor-level prompt failed to show reliably. Raising it at runtime allowed a 43-cargo extraction, which awarded 43 credits and 86 XP, recorded one artifact and returned the player to staging. The saved build includes raised controls at both gates.
- The cosmetic locker action spent 30 of those credits and equipped the Ion Trail.
- The updated build showed a pulse warning, damaged a player in the exposed yard and banked 8 cargo at the South Gate for 16 XP. The Studio output log for that run was empty.
- In a two-client local server session, both clients queued and entered the same expedition. Both attempted to recover the same crystal and it was awarded once. Two players activated separate relays and both clients observed the shared relay count. One player lost cargo and respawned in staging on death while the other stayed in the round. The surviving player extracted at the North Gate with an independent result and profile.

Studio test scripts positioned characters and inspected state. Interactions used keyboard input or the client ProximityPrompt hold API. The lobby buttons were not individually clicked through. The two-client test used Studio's local server and client processes.

## Pending
Live DataStore persistence and reconnects, device and controller layouts, performance profiling, round timeout, long-running load tests, and private release validation.

## Meridian Array survey update
A single-client Studio run verified six field amber crystals and two bunker samples, collected both bunker samples for 36 cargo, and extracted at the designated north gate for 56 credits and 112 XP including the 20-cargo contract bonus. The Early Extraction condition was observed. A Studio capture recorded the bunker and contract HUD.

## Artifact collection
A new Studio run synchronized all three relays and checked the three artifact values (35, 40 and 45). A recovered Phase Lens counted as 35 cargo and stayed out of the inventory until extraction. The South Gate banked 35 cargo for 35 credits and 70 XP, with one Phase Lens and zero contract bonus. The Inventory, Continue, and Queue expedition buttons were clicked in the Studio client.

## Training deck
Clicked Guide and Start training in Studio. Recovered the practice sample, used the practice extraction control, and verified return to staging and zero XP or credits. Reopening training reset the tutorial to step one. Tested the revised compact HUD in the narrow Studio viewport and clicked Return to lobby.

## Server rankings
Opened Profile and View server rankings in a Studio client. Verified the empty state, then replicated a test profile with one extraction and 72 best cargo. The open view refreshed and showed the player in first place. This update was exercised with one connected client; multi-player ordering was reviewed in code.

## Profile storage resilience
Exercised the ProfileData module in Studio with legacy data and simulated storage errors. Checked that replaying an acknowledged batch does not grant credits or contracts twice, a later sequence applies once, separate sessions merge independently, retry delays are 1 then 2 seconds, and cancellation stops before calling storage. Verified the normal lobby profile and the recovery screen with a simulated unavailable state. The retry action restored the lobby in Studio. Live DataStore remains pending.

## Parties and matchmaking
Started a server with four Studio clients. Player1 invited Player2, who accepted. The party queued for Squad with Player3 and stayed waiting at three operators. Player4 filled the last slot and all four entered the same squad. The same premade party then entered Duo while the other clients remained in staging. Player3 joined Solo during the Duo expedition and entered after it ended. Expedition transitions for this pass were accelerated using test-only player deaths. A packing fixture also confirmed that the matcher skips a trio when it can complete a squad with two compatible pairs.

## Signal repeaters
Two independent Studio clients queued in Duo and were matched together. After staging them on the accessible sides of the east and west repeaters, each client held Calibrate at its station. Both clients reached 2/2 with no remaining synchronization timer. One extracted through South Gate and banked 15 credits and 30 XP. The teammate who died received no bonus. Captured the completed HUD at West Repeater. The synchronization expiry still needs a dedicated playtest.

## Operations wing and final-build regression
Visually inspected Crew Dispatch in the saved Studio build and captured it without the HUD. Clicked Mode to switch from Solo to Duo, opened the Party page, and confirmed the operator cycle is hidden when there are no candidates. Temporarily sized the live lobby console to 310 by 215 pixels and scrolled to the mode controls. This did not use a physical mobile or console device. In the final saved build, a solo player calibrated one repeater, extracted at North Gate, and correctly banked 15 credits and 30 XP. The final run returned an empty Studio output log.

## Glacier Relay rotation
In a single-client Studio session, entered Meridian at its original spawn, used a test-only death to end the round, and confirmed the next destination became Glacier Relay. Entered Glacier, recovered an amber crystal for 18 cargo, saw damage in the cryogenic surge zone, and verified Meridian loot and gates remained disabled. Extracted via Glacier North Gate for 18 credits and 36 XP and confirmed the next destination returned to Meridian. Staged the character with Studio commands and used client prompt holds for recovery and extraction. Glacier's full relay vault and multiplayer routing still need dedicated passes.

## Awaiting Studio playtest: objective waypoints and Glacier vault route
Written outside Studio and not yet played. Replace `NullwakeConsole` and `NullwakeExpedition` with the files in `src/`, then check:
- Solo on Glacier Relay: three SYNC RELAY markers appear in the shelters, each disappears after Synchronize, and the HUD counts 0/3 to 3/3.
- After the third relay, VAULT ARTIFACT markers appear on the three vault orbs and each marker goes away once recovered.
- When the gates open, both gates show EXTRACT markers and the contract gate has a star. Extracting still returns to the lobby with the right reward.
- In training and in the lobby no markers are visible.
- Duo or Squad on Glacier Relay: one player syncs a relay and the marker disappears for every teammate. Two players recover different artifacts and each is credited once.
- Repeat one round on Meridian Array to confirm its relays and gates are marked too.
- The Studio output log stays free of errors.

### Multiplayer UI blocker
Computer Use reported that the point was over msedge.exe, not target RobloxStudioBeta.exe. Re-activation returned "user input was detected in this window; call get_window_state before continuing". A fresh observation still showed the unrelated foreground window. No further desktop input was sent. The Glacier Duo/Squad marker and independent artifact award tests remain pending. Waypoint commits are held from origin/main.

### Solo waypoint pass
Meridian showed three relay waypoints, two gate waypoints and exactly one contract star. Glacier's relay waypoints decreased from three to zero, then three artifact waypoints appeared. The Phase Lens waypoint disappeared after collection. Glacier North Gate banked 35 credits and 70 XP, with one Phase Lens. No waypoints were visible in the lobby or training. The first scripted hold did not activate from its staging position (AssistantCommand:6: 3); one retry from the opposite side succeeded. Output included an Assistant plugin version warning and the test assertion; no expedition script errors were observed. The Duo or Squad pass remains pending.

## Expedition feedback
In Solo, verified the lobby training link text and first-round objective tip. A real pickup created a floating cargo label and the Roblox chime loaded in Studio. In a real damaging pulse the measured additional rotation was 0.0057 radians. Relay activation advanced the relay counter. Extraction flashed, banked eight credits and selected its chime variant. Exact floating-point comparisons of Sound.PlaybackSpeed failed (AssistantCommand:4 and AssistantCommand:10); a tolerance check confirmed the .92 and .72 variants. The relay cue was replayed in isolation for its recheck. Audio loading and pitch selection were checked programmatically; audible playback was not independently monitored.

## Gate closing window
Used a temporary 86-second Studio fixture with a six-second warmup. The final-minute warning appeared. On Meridian an actual hold extracted about four seconds before closure. On Glacier the closed gate lost its prompt and waypoint, its HUD notice named the remaining gate, and extraction through the still-open contract gate succeeded. The first HUD assertion sampled on replication before drawing (AssistantCommand:13); a delayed observation found the warning and the targeted boundary retry passed. Restored and verified the production six-minute source before saving.

## Glacier Duo waypoint verification
Server & Clients ran two local clients. After a test-only death in Meridian to advance rotation, both requeued and entered Glacier. Each relay interaction reduced the marker count on both clients from three to zero. Player1 recovered Phase Lens for 35, Player2 recovered Signal Archive for 40, and both extracted through North Gate with only their own artifact granted. The first scripted hold targeted the wrong client (AssistantCommand:3: assertion failed!); resolving each MCP client by LocalPlayer identity and retrying once succeeded. Character positioning used Studio commands; interactions used actual client prompt holds.

## Normal-speed play and route readability
Started Solo through the actual lobby button. Walked at standard speed to a Meridian crystal and North Gate, collected 8 cargo, and banked 8 credits and 16 XP before returning to staging. In the revised build both maps showed gate approach strips and standby signs. Meridian entered the open state; both map-specific hazard warnings rendered four perimeter strips. Verified one distance-marked target and an off-screen turn cue from spawn. Play screenshots are in screenshots/route-meridian.jpg and screenshots/route-glacier.jpg. Glacier was captured before the final gate-status sign was lowered.

## Expedition results
A Meridian run collected 18 cargo and failed through a QA character death. The result showed 18 unbanked cargo and zero credits and XP. A low-health pulse setup had not eliminated the character (AssistantCommand:5: assertion failed), so the failure path was checked via the character death event. Clicked Queue again and verified previous reward and result fields were clear in Glacier. Completed its three relays, collected one Phase Lens and extracted at North Gate. The card showed 35 cargo secured, Phase Lens, 35 credits, 70 XP and three synchronized relays. Both cards were captured in Play mode.

## Team recovery
Two Studio clients matched as Duo with a temporary shorter pulse cadence. A real lethal pulse downed Player1 with eight cargo. A Player2 hold revived them in the 15-second window and kept all cargo with Player1. A later lethal pulse expired and spawned one bag, which Player2 recovered once and banked for exactly eight credits with one revive credited. Player1 received zero. The Solo regression used a lethal Glacier surge and immediately ended the run without a revive window or bag. Server log was empty. Production pulse cadence was restored before saving. Quad Squad and disconnected-player recovery were not exercised.

## Environmental variation
Using a temporary 17-second weather start, Meridian displayed its grid outage and darkened without changing walk speed. Glacier selected offsets in the three approved relay aisles. A whiteout reduced exposed walk speed from 16 to 12, returned to 16 under shelter, and cleared both the tint and movement modifier afterward. The first scripted hold at the moved relay did not activate (AssistantCommand:9: assertion failed); staging at the normal six-stud approach and retrying once succeeded. Took a Play screenshot with simultaneous whiteout and cryogenic-surge warnings. Restored production weather timing before saving.

## Null Drone
On Meridian verified patrol movement, artifact pickup through the real vault, carrier detection, scan warning before pursuit, and an actual EMP hold. An early rearm assertion saw the mode and prompt out of sync (AssistantCommand:3), then the target run ended before the follow-up (Null Drone is not a valid member of Folder Workspace.Nullwake.Meridian). Moved rearm into the drone update tick and verified a full disable and rearm cycle without a carrier. Round end removed the drone and panel. Auto-review rejected widening the spawn guard to Glacier with 'This action was rejected due to unacceptable risk' because Glacier had not yet been tested. Kept the Meridian restriction and verified Glacier remained unchanged.

## Progression and field scanner
In Studio, Q opened the free scanner for a fresh operator and displayed four nearby salvage marks. Retrying while cooling down did not extend the scan. With a temporary seven-second gate warmup, a real extraction granted 50 additional XP and a second same-day extraction granted no repeat bonus. ProfileData merge fixtures verified replayed receipts, a new session on the same UTC day and the next day. Below level 3 the ribbon stayed locked. A direct tool require did not share the live Profile module session (AssistantCommand:3: attempt to index nil with xp), so a temporary level-3 load fixture verified actual equip at zero cost. Restored both production files and verified source identity. Live DataStore, touch and console controls remain unverified.

## Meridian vault race and crew collection
A normal Solo deployment reached guaranteed landing salvage in 4.1 seconds and banked eight credits before the vault opened. The first scripted gate hold failed (AssistantCommand:6: assertion failed); the player was 3.70 studs from an enabled gate and one normal E hold completed extraction. Moved the gallery aside after observing that it obscured the staging camera; the inventory and gameplay checks below used the revised build. The desktop helper reported 'Kernel state was reset after inactivity' twice on separate idle resumes; reinitializing once per occurrence restored access.

Two real Studio clients formed a party and deployed to the three-minute Meridian at normal timing. Both walked to landing salvage. Without synchronizing the relays, Player1 reached the vault on foot and observed it open at 96.3 seconds. Player1 recovered the Flux Compass and banked 98 cargo. Player2 saw the Compass unavailable and both other relics still available, walked to and recovered the Signal Archive, and lost the full 53 cargo at the unmodified round deadline. Player1 selected the owned Compass, and Player2 saw the attributed exhibit after walking to it in staging. One leader queue action sent both into a clean, six-minute Glacier Duo. The party and display interactions used the same remote actions as the UI; the Solo deploy button and extraction key were physically exercised. The 72-second all-relays branch and persistence of the showcase choice are separate checks.

### Saved-build follow-up
Opened the saved be6b6b6 build in Solo. A new profile could not display an unowned Flux Compass. At production timing, navigated to all three relays at standard speed and held each prompt. The third relay synchronized at 60.9 seconds. The vault opened at 72.2 seconds, ahead of the independent 96-second failsafe tested in Duo.

### 2026-12-04 — Expedition queue
- Reproduced in the previous local Studio build. The Locker hid the queue control. One player could join Duo with the Locker closed but saw no countdown, and a repeat press removed that player from the queue.
- Studio Solo: selected Solo, started from the pinned control, saw the countdown, extracted through Meridian Array North Gate at normal timing, and rejoined from Queue again. Duplicate join requests preserved the queue entry.
- Saved build smoke test: opened Cosmetic Locker and confirmed that the queue bar remained visible. A single Duo client and two additional join requests still counted as 1/2. Cancel returned to Queue Duo. A runtime-only 300 × 110 scroll-panel check kept the primary action above the panel. See screenshots/queue-locker.jpg.
- Pending: two independent Duo clients, Duo party and waiting behind an active round. The Studio test server opened with zero clients. Adding clients did not open a client window, and capturing the main Studio control to change the count returned “encode capture bitmap failed: window crop is outside captured monitor”.

### Meridian first-minute guidance
Normal-speed Studio Solo, via the lobby action and gameplay prompts. Walked to a landing crystal, recovered 8 cargo and banked it at North Gate. An initial gate probe was before opening and the retry after opening succeeded. The starter marker is a BillboardGui under PlayerGui, was visible at 9 studs, and the post-pickup HUD offered extraction or the gold vault route. In a separate round walked to the vault, waited for its normal opening, recovered the Flux Compass and saw two relics remaining. That run ended in Signal lost. The card showed 98 cargo and 1 artifact lost, named the Flux Compass, and paid zero. The vault prompt was probed before opening once, then worked after opening. Used no desktop or simulated key/mouse input.

### Meridian repeater detour
Normal-speed Studio Solo recovered the landing crystal, saw both +25 repeater markers, walked to West Repeater, calibrated it before the vault opened and saw the reward pending extraction. At North Gate the run banked 8 cargo and 25 signal bonus for 33 credits. Glacier keeps the existing 15 reward in source.

### Vault and result card polish
In normal Solo, walked to Meridian's vault, confirmed all three name/value markers at opening and recovered the Flux Compass. The updated Compass model had its needle point. North Gate extraction showed 90 cargo, Secured: Flux Compass and 90 credits. Queue again stayed in view when the live card was reduced to 300 by 175. Reused the button's queue request from the visible result without simulated UI input. An initial assertion sampled before the next expedition; the retry confirmed a clean Glacier spawn and unchanged 15-credit signal bonus. Collected 8 cargo and extracted through Glacier North Gate at normal timing.

### Glacier first salvage
Replayed from a fresh Meridian extraction into Glacier. The shared first-salvage marker still worked on Meridian. Glacier began with empty cargo and marked the first crystal off to the left. Walked to it and recovered 18 amber cargo. The starter marker cleared and North Gate banked all 18 at normal round timing. Verified the opening instruction and standby gate in a Studio MCP capture.

### Meridian repeater choice
Normal Solo from the lobby on both branches. Survey at West Repeater showed two bunker markers. A second choice was rejected, the scan expired, and 26 cargo banked without the repeater credit bonus. To address the stale prompt, added local visibility gating. A new Solo used Choose credits, verified both prompts disappeared, waited for the vault, recovered Flux Compass and saw two other relics remain. North Gate banked 98 cargo with the additional 25-credit repeater bonus. The result replay request reached a clean Glacier round with no carried survey, choice, cargo or banked reward. An initial assertion sampled before the replay entered Expedition; the deferred observation passed.

### Glacier shelter and vault route
Normal Solo from lobby via an early Meridian extraction (8 cargo and no repeater bonus), then Glacier. Relay 2 and Relay 3 registered with the separated prompt. The route to Relay 1 initially returned “Can not find a route to the destination” and the prompt was 44.67 studs away. A single approach via the shelter entrance registered Relay 1 and opened the vault at 3/3. Whiteout in shelter preserved 16 walk speed, exposed traversal showed 12, and returning under cover set the shelter status. Walked to the vault, recovered Phase Lens for 35, waited for the South closure at the normal 30-second boundary, confirmed its prompt disabled and the HUD named North, crossed and banked the Phase Lens at North Gate.

### Vault and relic feedback
Normal Solo Meridian displayed the vault opening banner, Flux Compass recovery, and 90 cargo secured after North Gate. Queue again stayed in a runtime 300 by 175 card. The same replay action entered Glacier, all three relays opened the vault and the Lens, Archive housing and Compass needle were visible. A real Phase Lens pickup hid its shape. A test-induced death after the pickup showed 35 cargo lost, Lost: Phase Lens and zero reward. The Galaxy A06 emulator (705 by 338) showed the complete loss card and replay action, and the Duo 1/2 status and Cancel after a rapid cancel and rejoin. The emulator was returned to default. A rapid Dismiss, SelectMode Duo, Queue sequence reproduced an unintended Solo queue and is tracked separately.

### Rapid mode and queue transitions
Reproduced before the fix: rapid Dismiss, SelectMode Duo, Queue selected Solo. After the fix, used the same requests from a loss result and verified Duo 1/2. Mode changes while queued were ignored. Rapid Cancel, SelectMode Squad and two joins produced one Squad entry (1/4) and zero Duo entries. Rapid Cancel, SelectMode Solo and Queue started the countdown. Glacier then began with zero cargo/rewards and no prior scan, survey, weather or event banner. This run also confirmed both Meridian prompts disappeared after selecting Survey. Tested request flow and displayed feedback without simulated button input. Studio console returned no expedition errors.
Blaster and dash: one allowed shot for three rapid client requests, ray hit callback delivered 25 damage on a Play-only target, dash moved the character, Fire and Dash actions bound, and Studio Output contained no expedition errors. Mobile device activation in Client stalled and ended with Target is closed (INVOKE_ExecuteLuau.runCode_ToRequester, DMN_ID_PLAYCLIENT) when Play stopped. Physical input, hit marker and live drone combat need follow-up.
Drone Play regression: Meridian spawned scouts at 100 health and a Warden at 300, warning appeared before damage, four shots defeated a scout and its cargo could be recovered. A test loss and replay entered Glacier with full-health drones and no old cargo or drops. A Glacier laser also damaged the player. Character positions were staged in Play for targeting. Reinforcement cap and Warden drop probabilities not yet exercised. Galaxy A06 retry in Edit, then Play, confirmed visible Fire and Dash at 705x338. Restored default simulator.
Wisp Solo: first test lost the player to a scout at Meridian spawn. Moved scout patrols deeper into the map. Retest reached normal vault opening, recovered a Core, confirmed it was unbanked, then extracted at North Gate. HATCHED Pulsar (Rare) appeared and EquipWisp spawned a visible lobby model. Server fixture preserved old artifact data, replayed the same receipt without duplicating a Wisp and sampled 250 vault rolls at Rare or better. Other clients and production DataStore remain untested.
Simplified rules: both maps entered Play with a 180-second window and 30-second gate warmup. Meridian had no repeater prompts or automatic vault deadline; the gate opened with the vault still locked and banked 8 early cargo with no contract bonus. Glacier registered three real Synchronize holds in staged positions and opened its vault on the third. HUD showed Cargo and Wisps.
Daily progression: fresh Solo lobby showed Daily and credited 10 on day one. A real four-shot drone defeat advanced its goal. Isolated ProfileData merge exercised seven sequential days, same-day login across two sessions, replayed and cross-session goal completion, and missed-day streak reset. Old artifact data survived. Live DataStore reconnect remains open.
Final Play: lobby motif loaded (0.91s source), first Solo showed all three tips, Meridian North Gate banked 8, and a clean Glacier replay banked 18. The first Glacier hold was before warmup and returned No enabled matching prompt, then the gate-open retry passed. A real scout hit displayed the hit marker. A server fixture moved the target off a warning and received zero damage. Live Dash triggered during the warning was not observed. Studio output had the two early test assertions and no game script errors.
Day-7 hatch: a ProfileData fixture confirmed one payment and one winning receipt across two sessions, preserving legacy artifacts. A Play-only player attribute verified the DAY 7 HATCH / Parallax · Rare client display. Live DataStore and a seven-day real login remain untested.
Drone module fixture inside Studio Play verified the eight-drone cap, a Warden defeat in twelve 25-damage hits, the Epic-or-better Core branch with deterministic random values, and no duplicate drop from a defeated target. Scheduled live reinforcement timing was not exercised in this fixture.
Wisp Index in Solo: fresh catalog rendered all 20 slots and masked unknown species; fixture collection grouped regular and Shiny copies (2/20 discovered, 2 Shiny species); the index and its button stayed hidden in the expedition.
Wisp showcase Solo: staged ownership attributes produced an overhead rarity tag, enlarged follower, Hall of Wisps display and a Shiny Mythic announcement. Profile replay checks capped fusion at three stars and ignored stale submissions. Three copies fuse into one upgraded copy.
Blaster skins Solo: unearned Wisp Prism refused, Ember purchase debited 10 only once, and the gun and shot showed the Ember palette during an expedition.
Solo: Elite spawned with a crown and 180 health; three 40-health Swarmers arrived at the first natural reinforcement. Two staged live Swarmers died in two shots each and displayed x2. The warning still locks aim at the starting position.
Solo: at the natural two-minute Overload, Greed was 1.33, the alarm event fired and eight drones were active. Extracting with eight cargo paid the displayed bonus. Overload, Greed and the combat folder reset afterward.
Solo emulation: Galaxy A06 (705 × 338) and iPad 6th Gen (1023 × 768) showed 50 × 50 Fire and Dash controls inside the viewport, with no overlap between them and the HUD. Xbox One emulation confirmed L1 Index binding and the Wisps–Daily–Index focus links. Restored default simulator.
Solo audio: first cue probe sampled the Core too late. A delayed rerun verified loaded and playing Core, Mythic hatch, drone defeat, extraction, shot and hit cues at their configured pitches. Overload loop started and stopped with the active state.
Performance Solo: eight natural Overload drones staged nearby, with repeated shots. A nine-second window recorded 541 frames, median 16.7 ms and p95 18.2 ms, with eight simultaneous drone beams and zero new drone beam instances during the sampled window. After a controlled defeat, the drone folder, shot and alarm cleared.
Branding milestone: both original PNG exports verified at 512 × 512 and 1280 × 720, and the documented Solo Recover, Extract and Queue again path passed in Studio.
Iteration 1 Solo: baseline early runs banked 8 per map and reached gate lanes far from drones. After the change, a real blaster shot opened a cache before gate opening on both maps, its 4 cargo required pickup, and both North Gate extractions banked the cache cargo.
