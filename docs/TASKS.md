# Who builds what

Put your name next to a lane before you start, in a small PR (or ask Romke to).
One lane = one person (and their AI tool). Stay inside your lane's files; see AGENTS.md.

## Done

- [x] **Step 0: Foundation.** Rojo layout, split Config, Types, Palette, Strings, Remotes,
      Format, save data schema + migration, Grant, PackSource seam, PlayerState (in memory), CI.

## Next: one person, before anything else

- [x] **Step 1: click + one building, end to end.** Owner: Romke. Done in PR #1.
  - Server: Click remote with rate limit (`Config.RateLimits.ClicksPerSecond`), BuyBuilding for `Hut`,
    passive income tick, send `StateChanged` to the client.
  - Client: small UI helper module, HUD with currency (`Format.number`), click button, buy Hut button.
  - Sets the patterns everyone else copies (how a remote handler looks, how UI is built). Keep it clean.

## After step 1 is merged: these run in parallel

| Lane | Owner | Steps | Your files |
|---|---|---|---|
| A. Buildings & upgrades | Romke | 2 (done: #10, tested in Studio) | `server/Buildings*`, `server/Upgrades*`, `Config/Buildings`, `Config/Upgrades`, `Strings/Shop` |
| B. Packs & collection logic | Dion | 3, 4 (pity) | `server/Packs*`, `Config/Items`, `Config/Packs`, `Grant` item branch (contract PR) |
| C. UI screens | _(name)_ | 3 (reveal, collection screen), shop UI | `client/**`, `Strings/Packs`, `Strings/Collection` |
| D. Saving, prestige, plots | _(name)_ | 4 (prestige, win), 5 | `server/Data/*`, `PlayerState` (contract PR), `server/Prestige*`, `server/Plots*`, `Config/Prestige`, `Config/Plots` |

Notes:
- **C, shop UI:** lane A left a temporary test shop (`client/TestShop.luau` + its line in `Main.client.luau`).
  Delete both when the real shop screen replaces it.
- **B and C** meet at the `PackOpened` remote: agree on its payload first, in a `contract:` PR to `Remotes.luau`/`Types.luau`.
- **D, step 5:** DataStores only work in a published place with *Studio access to API services* turned on
  (Game Settings > Security). Use a separate test place for that.

## Last

- [ ] **Step 6: balance pass** against the 2-hour first completion / under 1 hour per prestige loop.
      One person, mostly edits `Config/*`. Owner: _(name)_
