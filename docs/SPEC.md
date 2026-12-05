# Game spec (draft)

> **Status:** draft. The genre is settled (incremental game); many details are still up for debate.
> Discuss changes with the team before building them, then update this file in a PR.
> Where this spec and AGENTS.md disagree on *how to work*, AGENTS.md wins.

## Team amendments to the original spec

The original spec (below) was written for one AI building everything in order. For a team:

- **Config is split into files** under `src/shared/Config/` (one per system). `Config/init.luau`
  combines them, so `Config.Items`, `Config.MaxCurrency`, `Config.PityThreshold`,
  `Config.CollectionSize` and `Config.Products` still work exactly as the spec says.
- **Strings are split the same way** under `src/shared/Strings/`, still one module (`Strings`).
- **ProfileStore is vendored** at `src/packages/ProfileStore.luau`, which Rojo maps to
  `ServerScriptService.Packages.ProfileStore` (Apache 2.0, licence in `licenses/`).
- **The save data shape exists from the start** (`src/server/Data/Schema.luau`, version + migration),
  so step 5 only connects ProfileStore instead of reworking every system.
- **Order of work:** the foundation and step 1 come first and are done by one person.
  After that, steps 2–5 run in parallel by system (see `docs/TASKS.md`). Step 6 comes last.

---

## Original spec

Clarifications to lock in:
- Acquisition split: Base buildings and upgrades are purchased directly with soft currency; packs drop collectable creatures, rare building blueprints, and pack-exclusive upgrades.
- Creatures: Each owned creature grants a passive currency/sec bonus (or multiplier) defined in Config in addition to counting toward collection completion.
- 3D Plots: Each of the up to 8 players gets an assigned 3D plot pad in Workspace. Unlocked buildings and creatures spawn as simple colored Parts (matching Palette) on that player's plot so neighbors can see progress; all HUD, shop, and pack UI lives in a 640x360 ScreenGui.
- Prestige reset: Prestiging resets soft currency, buildings, upgrades, and the current collection back to starting state, while incrementing permanent PrestigeCount and PrestigeMultiplier.
- Collection & Pity: Config.Items defines all collectable entries (with category and rarity); Config.CollectionSize equals #Config.Items. Server-side pityCounter increments on duplicate pulls, resets to 0 whenever any unowned item is pulled, and forces a random unowned item when pityCounter reaches Config.PityThreshold.
- Currency cap & offline rate: All currency additions clamp at Config.MaxCurrency (1e12) inside Grant. Offline earnings grant 100% of passive building income over elapsed time, capped at 8 hours.
- Rojo layout: Map src/shared -> ReplicatedStorage.Shared, src/server -> ServerScriptService.Server, src/client -> StarterPlayerScripts.Client. Require ProfileStore from ServerScriptService.Packages.ProfileStore.

Build a Roblox experience in Luau, managed with Rojo, edited in Studio. Target:
PC, mouse and keyboard, 16:9. English strings only, held in one module ready for
a LocalizationTable.

Design references, by layer, not by theme:
- Hearth and Hamlet: settlement/building shell, and the visual target for the UI.
- Chillquarium: pack opening and collection as the main draw.
- Tower Wizard: manual clicking layer, prestige, and a finite ending.
This is a Roblox game. Do not port mechanics that assume those engines.

Core loop:
- Primary verb: open packs with soft currency, reveal items, add to a collection.
- Buildings produce soft currency over time.
- Clicking is a secondary accelerator, not the main action.
- Packs contain mixed content types: buildings, creatures, upgrades.
- Win condition: complete the collection. That is the ending.
- On winning, prestige unlocks: reset progress for a permanent multiplier and
  repeat, faster, indefinitely. The multiplier reduces time to re-complete.

Pack contents:
- One pack pool, three rarity tiers, mixed item categories, each with its own
  card frame.
- Duplicates are allowed and convert to currency scaled by rarity. No outcome
  is worth nothing.
- Collection size is a single Config value. Tune it so the first completion
  takes about 2 hours of active play.
- Mercy rule: guarantee a missing item within a bounded number of packs, so the
  final item cannot stall the run indefinitely. Implement as a pity counter in
  Config, server-side, not client-side.

Economy and numbers:
- Luau doubles. Keep the ceiling at 1e12 so precision is never a concern.
- Format with K/M/B/T suffixes.
- All balance numbers in one ModuleScript, Config. No magic numbers anywhere else.
- Design target: first completion about 2 hours, each prestige loop under an hour.

Architecture:
- Server-authoritative economy. The client sends intents over RemoteEvents and
  never owns currency, inventory, multipliers or pack rolls. The server rolls
  packs and validates every request. Rate-limit the click remote and the pack
  remote separately.
- One place, one server, up to 8 players, each with an isolated plot and save.
  Players can see each other's plots and cannot affect them. No trading in v1.
- No third-party frameworks except ProfileStore. Plain Instances and a small UI
  helper module. No Roact or Fusion unless you justify it.

Saving:
- ProfileStore with session locking, one profile per player.
- Schema version field plus a migration function from day one.
- Autosave every 60 seconds, save on PlayerRemoving, handle BindToClose.
- Offline earnings from stored last-seen time, capped at 8 hours.

Monetization:
- Ship none of it. No Robux purchase surface, no premium currency, no game
  passes in this build. Instead, leave clean seams and stop there.
- Seams to build now, unused for now:
  - Packs are obtained through a PackSource abstraction, so an earned source and
    a paid source can coexist later without touching the pack roll or UI flow.
  - Currency and item grants go through one server-side Grant function, so a
    purchase can call it later without new code paths.
  - Config has an empty Products table with the shape already defined.
  - Do not read PolicyService or show any odds panel yet. Note in comments where
    the paid random item compliance layer will attach, so it is not forgotten.
- When monetization is added later, these apply and must not be designed out now:
  paid packs are Paid Random Items under Roblox policy, needing odds disclosure
  before purchase, a PolicyService check on ArePaidRandomItemsRestricted that
  hides the surface rather than refusing the sale, odds generated from the same
  Config the server rolls from, and a Studio Player Emulator test path.
- Do not add leaderboards, badges or social features in v1.

UI and art:
- Frames, TextLabels and UIGradient only. No uploaded images, no asset IDs.
  Placeholder art means coloured rectangles and text.
- One fixed palette in a Palette module, pixel-styled, Hearth and Hamlet as the
  tonal reference.
- 640x360 design resolution with UIScale, scaling cleanly to 1920x1080.
- If real art is added later, ImageLabels must use ResampleMode = Pixelated.

Work in this order and stop after each step so I can check it in Studio:
1. click action plus one building, server-authoritative, rate-limited remotes
2. full building and upgrade set
3. pack opening, reveal sequence, collection screen, duplicate conversion
4. collection completion win condition, pity counter, prestige
5. saving, session locking, offline earnings
6. balance pass against the 2 hour target

Don't add anything I didn't ask for. Ask me before starting if anything above
contradicts itself.