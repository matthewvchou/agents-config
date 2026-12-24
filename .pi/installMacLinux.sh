#!/usr/bin/env bash
# Script for Linux & MacOS
# Copies AGENTS.md and extensions/ from this repo's .pi/agent into ~/.pi/agent,
# then downloads Matt Pocock's skills with `npx skills` into ~/.pi/agent/skills.
# Also copies this repo's own skills from .agents/skills into ~/.pi/agent/skills.
# Overwrites ~/.pi/agent/AGENTS.md and same-named files under ~/.pi/agent/extensions/ and ~/.pi/agent/skills/.
# Requires Node.js (npx), git and network access. Pi and llama.cpp must be installed separately.
set -euo pipefail

SKILLS=(
  code-review codebase-design diagnosing-bugs domain-modeling grill-me grill-with-docs
  grilling handoff implement implement-spec improve-codebase-architecture prototype
  research retro setup-matt-pocock-skills tdd teach to-spec to-tickets triage
  wayfinder writing-for-agents
)

# Resolve the source from the script location so it works from any directory.
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/agent"
dest="$HOME/.pi/agent"

mkdir -p "$dest/extensions" "$dest/skills"
cp "$src/AGENTS.md" "$dest/AGENTS.md"
cp -R "$src/extensions/." "$dest/extensions/"

# `npx skills` cannot target ~/.pi/agent, so install into a temporary project and copy from there.
staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
(cd "$staging" && npx -y skills@latest add mattpocock/skills -a pi -s "${SKILLS[@]}" --copy -y)
cp -R "$staging/.agents/skills/." "$dest/skills/"
# Git does not track empty folders, so .agents/skills is absent when the repo has no skills of its own.
if [ -d "$src/../../.agents/skills" ]; then
  cp -R "$src/../../.agents/skills/." "$dest/skills/"
fi

find "$dest/AGENTS.md" "$dest/extensions" "$dest/skills" -type f
