# Joining the project

You'll work with your own AI tool (Claude Code, Codex, OpenCode, Antigravity, Cursor, ...).
Everyone's work meets in this GitHub repo. Nobody shares a Studio session for code,
so your agent can't break anyone else's work and theirs can't break yours.

Setup takes about 20 minutes, once.

## 1. Accept the invite

Romke adds you as a collaborator on GitHub. Accept the e-mail invite, or open
<https://github.com/Tsugetsuix/roblox-incremental> while logged in.

## 2. Install the tools (once)

- **Git:** <https://git-scm.com/downloads>
- **Roblox Studio:** <https://create.roblox.com/>
- **Rokit** (installs the project's other tools in the right versions): download the latest
  release for your system from <https://github.com/rojo-rbx/rokit/releases>. On Windows, unzip it and
  double-click `rokit.exe` (or run `rokit.exe self-install` from a terminal). Restart your terminal afterwards.
- **VS Code** (optional, nice for reading code): <https://code.visualstudio.com/>

## 3. Get the project

Open a terminal in the folder where you keep projects:

```
git clone https://github.com/Tsugetsuix/roblox-incremental
cd roblox-incremental
rokit install
```

`rokit install` installs Rojo, StyLua and Selene in exactly the versions in `rokit.toml`.
If it asks whether to trust the tools, say yes.

Then install the Rojo plugin into Studio:

```
rojo plugin install
```

## 4. Open your own test place

```
rojo build -o test.rbxl
rojo serve
```

Open `test.rbxl` in Studio, then **Plugins > Rojo > Connect**. Any change to the files now
shows up in Studio straight away. Leave `rojo serve` running while you work.
`test.rbxl` is yours alone and never gets committed.

## 5. Connect your AI tool

1. Open your AI tool **with the `roblox-incremental` folder as its project folder**.
   That way it reads `AGENTS.md` (the team rules) automatically.
2. Optional, so your agent can see and playtest Studio: in Studio, open **Assistant**,
   click **… > Manage MCP Servers** and turn on **Enable Studio as MCP server**. Then connect
   your tool (Studio's Quick Connect lists the supported ones).

Your agent writes code **in the repo files**, never directly in Studio.

## 6. Every time you work on something

```
git checkout main
git pull
git checkout -b lane/what-you-are-doing      (e.g. packs/roll)
```

Tell your AI something like:

> Read AGENTS.md, docs/SPEC.md and docs/TASKS.md. I own lane B. Build the pack roll on the server.

Test it in Studio. Then:

```
stylua src/shared src/server src/client
selene src/shared src/server src/client
git add -A
git commit -m "Packs: server-side pack roll"
git push -u origin packs/roll
```

Open the link git prints to create a **pull request**. CI checks it automatically (formatting,
lint, and that the place builds). Someone else reviews it, then it gets merged into `main`.

## The 5 rules that keep us from breaking each other's work

1. Never push to `main`. Always a branch + pull request.
2. Stay in your lane's files (`docs/TASKS.md`).
3. Small PRs, one feature each. Merge often.
4. `Types.luau`, `Remotes.luau`, `Schema.luau`, `Grant.luau`: changes go in their own small
   PR titled `contract: ...`, and you tell the group first.
5. Pull `main` before you start something new.

## Stuck?

- CI red? Click "Details" on the PR. Usually StyLua (run the `stylua` command above) or a Selene warning.
- Merge conflict? Ask your AI: "Rebase my branch on main and resolve the conflicts. Keep both changes."
- Not sure if something is in scope? Ask in the group before building it.
