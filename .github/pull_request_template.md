## What this changes

<!-- One or two sentences. Which step / system? -->

## How I tested it in Studio

<!-- e.g. "Played solo, clicked 50 times, currency went up, rate limit kicked in" -->

## Checklist

- [ ] Only touches the folders/files of my system (see AGENTS.md "Ownership")
- [ ] No balance numbers outside `src/shared/Config/`
- [ ] No player-facing text outside `src/shared/Strings/`
- [ ] No colours outside `src/shared/Palette.luau`
- [ ] Changes to `Types.luau`, `Remotes.luau` or `Data/Schema.luau`? Then this PR does nothing else, and Schema.Version + a migration were added if save data changed
- [ ] CI is green
