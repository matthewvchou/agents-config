# agents-config
Repo to track configuration files (*.md, skills, MCP, etc.) and personal preferences for AI coding agents.

## Contents

```
.claude/
  CLAUDE.md                              # general guidelines
  installMacLinux.sh                     # installer for macOS / Linux (bash script)
  installWindows.ps1                     # installer for Windows
  settings.template.json                 # settings merged into ~/.claude/settings.json
  statusline.sh                          # statusline script (bash, no jq needed)
  rules/coding/CODE-STYLE.md             # code style rules
  rules/communication/COMMUNICATION-STYLE.md  # chat/response rules
  skills/                                # your own skills (optional)
.pi/
  installMacLinux.sh                     # installer for macOS / Linux (bash script)
  installWindows.ps1                     # installer for Windows
  agent/AGENTS.md                        # general guidelines and rules for Pi
  agent/extensions/statusline.ts         # statusline extension
```

## Skills

The install scripts download some of [Matt Pocock's skills](https://github.com/mattpocock/skills). They are not stored in this repo.

To add your own skill, put it in `.claude/skills/<name>/SKILL.md`. The install scripts copy it to `~/.claude/skills/`.

## Install

Install these first:

- Node.js (for `npx`)
- Git (on Windows, [Git for Windows](https://git-scm.com/download/win))

Run the script for your operating system. Each script:

1. Creates the home `.claude/rules` and `.claude/skills` folders if they do not exist.
2. Copies `.claude/CLAUDE.md` to `~/.claude/CLAUDE.md` (`%USERPROFILE%\.claude\CLAUDE.md` on Windows).
3. Copies `.claude/statusline.sh` to `~/.claude/statusline.sh`.
4. Copies everything under `.claude/rules/` into `~/.claude/rules/`.
5. Creates `~/.claude/settings.json` from `.claude/settings.template.json` if it does not exist. If it exists, merges the template into it (see below).
6. Downloads the latest [Matt Pocock skills](https://github.com/mattpocock/skills) with `npx skills` into `~/.claude/skills/`.
7. Copies everything under `.claude/skills/`, if the folder exists, into `~/.claude/skills/`.
8. Lists the installed files.

Re-run the script to update the Matt Pocock skills.

This makes the rules and skills apply to every project.

**This overwrites `~/.claude/CLAUDE.md`, `~/.claude/statusline.sh`, and any same-named files under `~/.claude/rules/` and `~/.claude/skills/`.**
Back those up first if you have your own. Other files in `~/.claude` are not touched, except `settings.json` as described below.

### settings.json merge

The template turns off several features: a list of denied tools (`permissions.deny`), claude.ai connectors, bundled skills, remote control, workflows, and artifacts. It also sets the statusline (`statusLine`).
When `~/.claude/settings.json` already exists, the merge works like this:

- `permissions.deny`: the template entries are added to your existing entries, with no duplicates. Your own entries are kept.
- `disableClaudeAiConnectors`, `disableBundledSkills`, `disableRemoteControl`, `disableWorkflows`, `enableArtifact`: set to the template values.
- `statusLine`: set to the template value, so a statusline you configured yourself is replaced.
- `enabledPlugins`: **overwritten with `{}`. This disables every plugin, and re-running the installer disables any plugin you enabled since.**
- All other keys are left as they are.

On macOS / Linux the merge needs `jq`. If `jq` is missing, the merge is skipped and the file is unchanged. If the file is missing, the template is copied as-is and `jq` is not needed.
If your existing `settings.json` is not valid JSON, the merge is skipped and the file is unchanged.

The scripts locate the repo's `.claude` folder from their own path, so you can run them from any directory.

### Windows (PowerShell)

```powershell
.\.claude\installWindows.ps1
```

If execution policy blocks it:

```powershell
powershell -ExecutionPolicy Bypass -File .claude\installWindows.ps1
```

### macOS / Linux (bash or zsh)

```bash
bash .claude/installMacLinux.sh
```

## Per-project setup

The install is global, but the engineering skills (`to-tickets`, `triage`, `to-spec`, etc.) also need per-repo configuration.
Run `/setup-matt-pocock-skills` once in **each project** before using them.

It asks about and records, for that project:

- Issue tracker (GitHub, GitLab, local markdown, or other).
- Triage label vocabulary (only if `triage` is installed).
- Domain doc layout (`GLOSSARY.md` and ADRs).

It writes an `## Agent skills` block to the project's `CLAUDE.md` (or `AGENTS.md`) and config files under `docs/agents/`.
Re-run it only to switch issue trackers or start over.
## Pi

Setup for the [Pi](https://pi.dev) coding agent with a local model. The `.claude` sections above do not apply to Pi.

Install these first:

- Pi
- llama.cpp
- Node.js (for `npx`)
- Git (on Windows, [Git for Windows](https://git-scm.com/download/win), which also gives Pi its bash)

The model is not configured by these scripts. Set it up in Pi yourself.

### Run

```bash
bash .pi/installMacLinux.sh
```

```powershell
powershell -ExecutionPolicy Bypass -File .pi\installWindows.ps1
```

Each script:

1. Copies `.pi/agent/AGENTS.md` to `~/.pi/agent/AGENTS.md`. **This overwrites an existing file.**
2. Copies `.pi/agent/extensions/` into `~/.pi/agent/extensions/`.
3. Downloads the latest [Matt Pocock skills](https://github.com/mattpocock/skills) with `npx skills` and copies them into `~/.pi/agent/skills/`, overwriting same-named skills. Review them, because Pi runs tool calls without asking for approval.
4. Lists the files.

Re-run the script to update the skills (`npx skills update` does not track them).

`.pi/agent/AGENTS.md` is a separate copy of `.claude/CLAUDE.md` and `.claude/rules/`. A change to one must be repeated in the other.

In Pi, run a skill with `/skill:name`, for example `/skill:grill-me`.
