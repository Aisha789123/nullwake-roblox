# Architecture

The checked-in place contains the Studio world. `src/BuildWorld.luau` records how it was constructed; it is an edit-time builder for a clean baseplate and is not a runtime dependency. `Profile.luau` maps to `ServerScriptService.NullwakeProfile`. `Expedition.server.luau` maps to `ServerScriptService.NullwakeExpedition`. `Console.client.luau` maps to `StarterPlayer.StarterPlayerScripts.NullwakeConsole`. Studio MCP is the integration path for this milestone.

The server owns expedition state, queue membership, salvage stock, relay progress, eligibility, distance checks, and reward math. A replicated Folder carries shared state and Player attributes carry individual state. A rate-limited RemoteEvent accepts fixed lobby intents. The client renders player and shared state with a server-synchronized clock. Proximity prompts drive interactions on supported input devices. The server loads profiles before admitting players. Production profile changes are merged with DataStore UpdateAsync. Studio deliberately uses in-memory profiles so local tests do not touch live data. Persistence has not been exercised in a cloud place.

Artifact collection is keyed by stable IDs. An expedition keeps unbanked artifacts in server memory. Extraction transfers these counts and any completed survey contract to the player profile. Older profiles retain lifetime artifact totals and begin with an empty per-type collection.

Training uses a separate physical deck and per-player step attributes. Server-side prompts verify distance and step order. The training path never enters the expedition queue or invokes profile reward operations.

ProfileData.luau maps to ServerScriptService.NullwakeProfileData. It normalizes legacy profile records and merges pending updates with per-session sequence receipts. Profile reads and saves retry up to three times. An unavailable profile blocks expedition entry until a successful retry. Receipts from inactive sessions are retained for seven days.

NullwakeParty owns server-local membership and invitations. Queue entries snapshot party membership and are indexed by player for cancellation. The matcher packs compatible entries without splitting parties, compares the oldest ready team across modes, and gives every launched team a shared server-issued ID.

The expedition scheduler rotates a map catalog. Each entry owns its launch coordinates, salvage, vault relays, extraction controls, repeaters and hazard area. Runtime prompts validate the active map and round membership. Inactive map salvage and extraction prompts stay disabled.
