# agents-config
Repo to track configuration files (*.md, skills, MCP, etc.) and personal preferences for AI coding agents.

## Harnesses Tracked

```
.agents/skills/      # Own skills, shared by every harness
.claude/             # Claude Code
.pi/                 # Pi (Local Agents)
```

## Install

Prerequisites:

- Node.js (for `npx`)
- Git

Run the script for your operating system. It copies the configs and skills into your home folder. Re-run it to update.

**Warning:** this overwrites same-named files, and the Claude Code install disables all plugins.

### Claude Code

```bash
bash .claude/installMacLinux.sh
```

```powershell
powershell -ExecutionPolicy Bypass -File .claude\installWindows.ps1
```

Then run `/setup-matt-pocock-skills` once in each project.

### Pi

Install [Pi](https://pi.dev) and llama.cpp first, and set up your model in Pi.

```bash
bash .pi/installMacLinux.sh
```

```powershell
powershell -ExecutionPolicy Bypass -File .pi\installWindows.ps1
```
