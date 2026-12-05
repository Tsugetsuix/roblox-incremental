# Rules for AI agents (and humans) working in this repo

This file is read by every AI tool the team uses (Claude Code reads it through `CLAUDE.md`).
Follow it exactly. If a task would break one of these rules, stop and ask the human instead.

## What this project is

A Roblox incremental game in Luau, managed with Rojo, edited and tested in Roblox Studio.
The design spec is `docs/SPEC.md`. Parts of the design are still being discussed:
if the spec is unclear or contradicts itself, ask; do not invent mechanics.
**Do not add anything the spec or the task did not ask for.**

## Project layout

| Folder | Becomes in Studio | What goes there |
|---|---|---|
| `src/shared` | `ReplicatedStorage.Shared` | Config, Types, Palette, Strings, Remotes, Format; code both sides need |
| `src/server` | `ServerScriptService.Server` | All game logic and the economy |
| `src/client` | `StarterPlayerScripts.Client` | UI and input only |
| `src/packages` | `ServerScriptService.Packages` | Vendored third-party code (ProfileStore). Never edit. |

Studio is only where you run and test. **The repo is the source of truth for code.**
Never write scripts directly in Studio: they are lost or overwritten on the next Rojo sync.

## Hard rules

1. **Server-authoritative.** The client sends intents through `Remotes` and never owns
   currency, inventory, multipliers or pack rolls. The server validates every request.
2. **All rewards go through `Grant.apply`** (`src/server/Grant.luau`); all spending through `Grant.spend`.
   Never write `data.Currency = ...` anywhere else.
3. **No magic numbers.** Every balance number lives in `src/shared/Config/<System>.luau`.
4. **No hard-coded text.** Player-facing English text lives in `src/shared/Strings/<Feature>.luau`.
5. **No hard-coded colours.** Use `src/shared/Palette.luau`.
6. **UI:** Frames, TextLabels, TextButtons and UIGradient only. No images, no asset IDs.
   Anything clickable is a TextButton (no ImageButton).
   640x360 design resolution with UIScale. If real art is ever added: `ImageLabel.ResampleMode = Pixelated`.
7. **No frameworks** except ProfileStore. No Roact/Fusion/Knit. Plain Instances.
8. **No monetization, leaderboards, badges or social features in v1.** Keep the seams
   (`PackSource`, `Grant`, `Config.Products`) but do not use them for Robux.
9. Every Luau file starts with `--!strict`.

## Ownership: stay in your lane

Work only in the files of the system you were assigned (see `docs/TASKS.md`).
Each system has its own Config file and Strings file, so you don't need anyone else's.

**Shared contracts** affect everyone. Change them only in a separate, small pull request
that does nothing else, and say so in the PR title (`contract: ...`):

- `src/shared/Types.luau`
- `src/shared/Remotes.luau`
- `src/shared/Config/init.luau`
- `src/server/Data/Schema.luau` (if save data changes: bump `Schema.Version` and add a migration; never edit old migrations)
- `src/server/Grant.luau`, `src/server/PackSource.luau`, `src/server/PlayerState.luau`

## Git workflow

- Never commit to `main`. Make a branch: `step1/click`, `packs/roll`, `ui/collection`, ...
- Small pull requests: one feature each. Big rewrites break everyone's work.
- Before starting: `git checkout main && git pull`, then branch.
- Before opening a PR: run `stylua src/shared src/server src/client` and `selene src/shared src/server src/client`.
- CI must be green. Another team member reviews before merging.

## Testing

Build your own test place from your branch: `rojo build -o test.rbxl`, open it in Studio,
then `rojo serve` and connect the Rojo plugin. If an AI tool is connected to Studio through
the Studio MCP server, it may playtest and read output, but code changes still go into the
files in this repo, never straight into Studio.
