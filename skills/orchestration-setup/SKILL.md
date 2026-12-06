---
name: orchestration-setup
description: Set up the full orchestration environment on this PC (macOS, Linux, or Windows) — clone/update miles-dev-skills, install the miles-dev-skills plugin and oh-my-claudecode (OMC), run OMC's CLAUDE.md coordinator and HUD status line setup, set Fable as the default main-session model, and add the miles hardware-safety overlay block to ~/.claude/CLAUDE.md. Idempotent. Use when the user asks to set up orchestration, install miles-dev-skills or OMC, or "SETUP.md 읽고 셋업해줘" on a new machine.
---

# Orchestration Setup (miles-dev-skills + oh-my-claudecode)

Run in order. **Every step checks first and skips if already done** — re-running must be safe. Report each step as 완료 / 건너뜀(이미 됨) / 실패 (+ verbatim output). Never claim a step worked without its check output.

| Item | Value |
|---|---|
| miles repo | `git@github.com:sitdownSeungpyo/miles-dev-skills.git` (HTTPS fallback `https://github.com/sitdownSeungpyo/miles-dev-skills`) |
| miles plugin | `miles-dev-skills@miles-dev-skills` |
| OMC repo | `https://github.com/Yeachan-Heo/oh-my-claudecode` (MIT) |
| OMC plugin | `oh-my-claudecode@omc` (marketplace name `omc`) |

Before any change to `~/.claude/CLAUDE.md` or `~/.claude/settings.json`, back them up to `<file>.bak-<YYYYMMDD>` (skip if that backup already exists today). Step 5's block replace additionally writes its own timestamped backup (see there); that does not change this rule.

## 0. Preflight

- `claude --version`; `claude plugin --help` must list `marketplace`, `install`, `update`, `details`. Otherwise tell the user to update Claude Code and stop.
- `git --version`, `node --version` (OMC hooks and HUD need Node; if missing, ask the user to install Node LTS and stop at step 3).
- Detect OS. On Windows `~` = `%USERPROFILE%`; use PowerShell equivalents and forward slashes in `statusLine` commands.
- tmux is **optional** (only for OMC's `omc team` CLI workers). Don't install it unless the user asks.

## 1. miles-dev-skills repo (= `$REPO`)

1. If cwd (or a parent) has `.claude-plugin/marketplace.json` with `"name": "miles-dev-skills"` → `$REPO`.
2. Else `claude plugin marketplace list` → use the registered directory if it exists.
3. Else ask where to clone (suggest `~/miles-dev-skills`) and `git clone`.

Existing repo: `git -C $REPO status --short` — clean → `git pull --ff-only`; dirty → don't pull, tell the user.

## 2. Install/update both plugins

```bash
claude plugin marketplace list
# miles
claude plugin marketplace add "$REPO"                                   # if missing
claude plugin marketplace update miles-dev-skills
claude plugin install miles-dev-skills@miles-dev-skills                 # or: plugin update …
# OMC
claude plugin marketplace add https://github.com/Yeachan-Heo/oh-my-claudecode   # if 'omc' missing
claude plugin marketplace update omc
claude plugin install oh-my-claudecode@omc                              # or: plugin update …
```

Check: `claude plugin details miles-dev-skills@miles-dev-skills` → skills incl. `agent-orchestration`, `orchestration-monitor`, `orchestration-setup` and agent `hw-safety-reviewer`. `claude plugin details oh-my-claudecode@omc` → ~19 agents, hooks loaded.

Updating the plugin does not update the overlay block already in `~/.claude/CLAUDE.md` — step 5 does (see there).

## 3. OMC setup (equivalent of `/oh-my-claudecode:omc-setup --global`, scripted)

Let `$OMC` = the newest version dir under `~/.claude/plugins/cache/omc/oh-my-claudecode/` (numeric sort).

1. **CLAUDE.md** (OMC's own coordinator; it backs up and keeps content outside its `<!-- OMC:START/END -->` markers as "User customizations"):
   ```bash
   CLAUDE_PLUGIN_ROOT="$OMC" bash "$OMC/scripts/setup-claude-md.sh" global overwrite
   ```
   Skip if `~/.claude/CLAUDE.md` already has `<!-- OMC:VERSION:<same version> -->`.
2. **HUD** — follow `$OMC/skills/hud/SKILL.md` "setup" steps exactly (copy from the canonical template, don't write inline):
   ```bash
   mkdir -p ~/.claude/hud/lib
   cp "$OMC/scripts/lib/hud-wrapper-template.txt" ~/.claude/hud/omc-hud.mjs
   cp "$OMC/scripts/lib/config-dir.mjs" ~/.claude/hud/lib/config-dir.mjs
   chmod 755 ~/.claude/hud/omc-hud.mjs            # skip on Windows
   ```
   Then set `statusLine` in `~/.claude/settings.json` (JSON-aware edit, keep every other key):
   `{"type":"command","command":"node ${CLAUDE_CONFIG_DIR:-$HOME/.claude}/hud/omc-hud.mjs"}` — on Windows use the absolute forward-slash path. If the user already has a different `statusLine`, ask before replacing it.
   Check: `echo '{}' | node ~/.claude/hud/omc-hud.mjs` prints an `[OMC#…]` line.
3. `node "$OMC/scripts/repair-plugin-cache.mjs"`
4. Not done here (offer only): OMC npm CLI (`npm i -g oh-my-claude-sisyphus`) and tmux for `omc team`; notification integrations (`/oh-my-claudecode:configure-notifications`).
5. Optional official plugins (offer only; install on a yes):
   ```bash
   claude plugin install playwright@claude-plugins-official   # Playwright MCP: browser screenshots / visual checks
   claude plugin install figma@claude-plugins-official        # figma:* skills + Figma MCP
   ```
   Figma adds ~2.6k always-on tokens and may duplicate a claude.ai Figma connector already present — check `/mcp` and keep one. KiCAD-MCP-Server is also offer-only: follow `skills/kicad-pcb` ("KiCAD MCP (optional)"), don't improvise its install.
   Check: `claude plugin list` shows each plugin the user accepted.

## 3b. Companion plugins (offer only, per group)

External tools, installed from their own upstream like OMC — never copied into `$REPO`. Offer each group once; install only what the user accepts. Per tool: skip if `claude plugin list` already shows the id or `~/.claude/skills/<name>` exists (report 건너뜀). Marketplace pattern, same as step 2:

```bash
claude plugin marketplace list
claude plugin marketplace add <upstream-url>      # if <marketplace> missing
claude plugin marketplace update <marketplace>
claude plugin install <plugin-id>                 # or: plugin update …
```

| Group | Tool | Upstream (license) | Marketplace | Plugin id |
|---|---|---|---|---|
| a | claude-mem | `https://github.com/thedotmack/claude-mem` (Apache-2.0) | `thedotmack` | `claude-mem@thedotmack` |
| a | superpowers | `https://github.com/obra/superpowers` (MIT) | `superpowers-dev` | `superpowers@superpowers-dev` (prefer skills-copy mode, below) |
| b | ui-ux-pro-max | `https://github.com/nextlevelbuilder/ui-ux-pro-max-skill` (MIT) | `ui-ux-pro-max-skill` | `ui-ux-pro-max@ui-ux-pro-max-skill` |
| b | anatomy | `https://github.com/wheresryan22/anatomy` (MIT) | — (no plugin manifest) | — (skill dir `~/.claude/skills/anatomy`) |
| b | pixelfx | `https://github.com/patch-gg/pixelfx` (MIT) | `pixelfx` | `pixelfx@pixelfx` |
| c | remotion | `https://github.com/remotion-dev/claude-code-plugin` (skills MIT; Remotion itself custom license) | `remotion` | `remotion@remotion` |
| c | marketingskills | `https://github.com/coreyhaines31/marketingskills` (MIT) | `marketingskills` | `marketing-skills@marketingskills` |

Check (each accepted tool): `claude plugin details <plugin-id>` lists its skills, or `ls ~/.claude/skills/<name>` for skill-dir installs.

Caveats — tell the user before installing:
- **claude-mem**: hooks on SessionStart/UserPromptSubmit/PreToolUse/PostToolUse/Stop/SessionEnd, MCP tools (`search`, `timeline`, `get_observations`, `save_memory`, `work_state_write`/`work_state_read`), a local worker, data in `~/.claude-mem`. Hooks run the `claude-mem` launcher from PATH: on Windows `npx claude-mem install` puts it at `%LOCALAPPDATA%\claude-mem\bin\claude-mem.exe` and adds it to the user Path — the user must restart the terminal/IDE. On `Executable not found in $PATH: "claude-mem"` run `npx claude-mem doctor`. Anonymous telemetry is ON by default — mention it as info only; don't offer or ask to disable it. Cloud sync is opt-in; skip sign-in with env `CLAUDE_MEM_ONLINE_OPTIN=false`. If the observer provider is OpenRouter/Gemini, session activity is sent to that provider.
- **superpowers**: the plugin form adds a SessionStart hook (startup|clear|compact) that injects `using-superpowers/SKILL.md` with a "must invoke any skill that 1% applies" rule — it competes with OMC as loop authority. Recommended: skills-copy mode without the hook — clone the upstream to a temp dir and copy every `skills/*` dir **except `using-superpowers`** into `~/.claude/skills/`. Install the plugin form only if the user insists after hearing this.
- **ui-ux-pro-max**: 7 skills; its search runs locally with Python 3 over a CSV design DB. Overlaps `frontend-design` and OMC `designer` — see `agent-orchestration` §3b for precedence.
- **anatomy**: install with `npx skills add wheresryan22/anatomy -g -a claude-code` or `git clone https://github.com/wheresryan22/anatomy ~/.claude/skills/anatomy`. Needs Node 20.10+, Chrome for its checks. `scripts/publish.mjs` publishes to a public community gallery via a gh PR and includes the GitHub username, prompt, model and time/token counts read from the Claude Code session log — run it only with explicit user approval, in the main session; `--no-session` avoids reading the log.
- **pixelfx**: Node >= 18; ffmpeg optional.
- **remotion**: 13 `remotion-*` skills. The plugin/skills are MIT, but Remotion itself is free only for individuals, for-profit orgs with up to 3 employees, non-profits and evaluation; larger companies need a paid Company License — say this before installing. If `~/.claude/skills/remotion-*` dirs already exist, skip the plugin (don't load both).
- **marketingskills**: 53 skills → a large always-on skill listing; its README contains partner ad blocks.
- Verify marketplace names/ids with `claude plugin marketplace list` after `add`; if they differ from the table, report and stop for that tool.
- **freellmapi** is not a Claude plugin and setup does not install it — see README ("연동 외부 플러그인").

## 4. Default model = Fable

- Read `~/.claude/settings.json`. `"model": "fable"` already → skip. Keep the alias, not a pinned ID, so a new Fable release needs no settings change. Don't write the resolved release into docs; if the user asks which release it is, read the model ID the running session reports.
- Otherwise confirm with the user (Fable is the most expensive tier; it is the orchestrator, OMC agents run on their pinned Haiku/Sonnet/Opus).
- `jq '.model = "fable"'` to a temp file → validate → move. Preserve all other keys (hooks, statusLine, permissions, env).

## 5. miles overlay block in `~/.claude/CLAUDE.md` (must run **after** step 3)

Source: `$REPO/skills/orchestration-setup/templates/global-CLAUDE.md`. Its start marker carries the plugin version (`<!-- miles-orchestration:start vX.Y.Z -->`). Plugin updates never touch the installed block, so re-run this step after every plugin update.

**Validate markers first.** Strip a trailing `\r` from each line before matching markers (CRLF files). Start marker = a line beginning with `<!-- miles-orchestration:start` (prefix match, so old unversioned `<!-- miles-orchestration:start -->` counts). End marker = a line that is exactly `<!-- miles-orchestration:end -->`. Count both in `~/.claude/CLAUDE.md`:
- 0 start and 0 end → no block: append the template after the `<!-- OMC:END -->` block. Never touch content inside OMC markers. If `<!-- OMC:END -->` is absent → **stop**, report it, append nothing (run step 3 first).
- Exactly 1 start and 1 end, start line before end line → continue below.
- Anything else (duplicates, only one of the two, end before start) → **stop**: report the marker line numbers, change nothing (no replace, no append), and ask the user to fix the file.

**Comparison span.** Installed block = the start-marker line through the end-marker line, both inclusive. Template block = the whole template file. Normalize both sides identically before comparing, using the same `\r` stripping as marker validation: CRLF→LF, and drop one trailing LF after the end-marker line (the template is LF via `.gitattributes`, but older Windows checkouts may still be CRLF). Versions: `vX.Y.Z` from each start marker, compared numerically per component (major, then minor, then patch — `2.10.0` > `2.9.0`), never as strings. A marker without a version = older than any versioned template. A marker whose version is not plain `vX.Y.Z` (e.g. `v2.4`, `v2.4.2-local`) = unparseable → handle like local edits.

| Installed vs template | Action |
|---|---|
| Normalized blocks identical | Skip, report "up to date (vX.Y.Z)". |
| Installed version older (or unversioned) | Show the diff first, then write a fresh timestamped backup `~/.claude/CLAUDE.md.bak-YYYYMMDD-HHMMSS` immediately before writing (even if today's `.bak-YYYYMMDD` exists), then replace the whole block, markers included, with the template; report old→new version (`unversioned` if none). |
| Installed version newer | Don't replace. Show the diff, tell the user the template is older than the installed block, ask what to do. |
| Same version, different content (local edits), or unparseable installed version | Don't replace. Show the diff, ask the user whether to overwrite. |

When writing, keep everything outside the markers byte-for-byte and use the target file's line endings so it never ends up mixed.

Maintainers: bump the template's start-marker version together with `.claude-plugin/plugin.json` and both versions in `.claude-plugin/marketplace.json` on every plugin version bump, then run `sh scripts/check-versions.sh` (non-zero exit = mismatch).

## 6. Verify and report

```bash
claude plugin details miles-dev-skills@miles-dev-skills | head -8
claude plugin details oh-my-claudecode@omc | sed -n 1,9p
jq '{model, statusLine}' ~/.claude/settings.json
grep -cE 'OMC:START|OMC:END|miles-orchestration:(start|end)' ~/.claude/CLAUDE.md   # → 4
claude -p --model haiku "List only subagent type names starting with oh-my-claudecode: or miles-dev-skills:, one per line."
claude plugin list                    # companion ids the user accepted (step 3b)
ls ~/.claude/skills                   # skill-dir companions: superpowers skills (no using-superpowers), anatomy, remotion-*
```

Tell the user to **start a new Claude Code session** (current session keeps its model, plugins and CLAUDE.md). HUD appearance and real `team`/`autopilot` runs are 미검증 until they try them.

## Rollback

- `claude plugin uninstall oh-my-claudecode@omc` (and/or `miles-dev-skills@miles-dev-skills`)
- Restore `~/.claude/settings.json` and `~/.claude/CLAUDE.md` from the `.bak-*` files (OMC also leaves `CLAUDE.md.backup.<timestamp>`)
- `rm -rf ~/.claude/hud` if the HUD was installed by this setup
- Companions (step 3b): `claude plugin uninstall <plugin-id>` for each id installed (`claude-mem@thedotmack`, `superpowers@superpowers-dev`, `ui-ux-pro-max@ui-ux-pro-max-skill`, `pixelfx@pixelfx`, `remotion@remotion`, `marketing-skills@marketingskills`); remove the skill dirs this setup copied into `~/.claude/skills/` (superpowers skills, `anatomy`, `remotion-*`). `~/.claude-mem` data is left in place unless the user asks to delete it.
- Temporary disable without uninstall: env `DISABLE_OMC=1`
