# roblox-incremental

A Roblox incremental game: open packs, complete the collection, prestige, repeat faster.
Built by a small team, each with their own AI coding tool, merging through pull requests.

- **New here?** Start with [`docs/ONBOARDING.md`](docs/ONBOARDING.md).
- **Who builds what:** [`docs/TASKS.md`](docs/TASKS.md)
- **Game design (draft):** [`docs/SPEC.md`](docs/SPEC.md)
- **Rules for AI agents and humans:** [`AGENTS.md`](AGENTS.md)

## Quick start

```
rokit install
rojo build -o test.rbxl
rojo serve
```

Open `test.rbxl` in Roblox Studio and connect the Rojo plugin.

## Third-party code

- [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) by loleris (MAD STUDIO), Apache 2.0.
  Vendored unchanged in `src/packages/` from commit `45c9847`. Licence: `licenses/ProfileStore-LICENSE.txt`.

<!-- test PR, safe to close -->
