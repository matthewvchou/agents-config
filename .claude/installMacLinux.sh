#!/usr/bin/env bash
# Script for Linux & MacOS
# Copies CLAUDE.md, statusline.sh, and rules/ from this repo's .claude into ~/.claude.
# Downloads Matt Pocock's skills with `npx skills` into ~/.claude/skills, then copies this repo's own skills from .agents/skills there.
# Overwrites ~/.claude/CLAUDE.md, ~/.claude/statusline.sh, and same-named files under ~/.claude/rules/ and ~/.claude/skills/.
# Requires Node.js (npx), git and network access.
# Creates ~/.claude/settings.json from settings.template.json, or merges the template into it (needs jq):
# template scalars and enabledPlugins overwrite, permissions.deny is a union, other keys are kept.
set -euo pipefail

MATT_POCOCK_SKILLS=(
  code-review codebase-design diagnosing-bugs domain-modeling grill-me grill-with-docs
  grilling handoff implement implement-spec improve-codebase-architecture prototype
  research retro setup-matt-pocock-skills tdd teach to-spec to-tickets triage
  wayfinder writing-for-agents
)

# Resolve the source from the script location so it works from any directory.
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="$HOME/.claude"

mkdir -p "$dest/rules" "$dest/skills"
cp "$src/CLAUDE.md" "$dest/CLAUDE.md"
cp "$src/statusline.sh" "$dest/statusline.sh"
cp -R "$src/rules/." "$dest/rules/"

template="$src/settings.template.json"
settings="$dest/settings.json"

if [ ! -f "$settings" ]; then
  cp "$template" "$settings"
elif ! command -v jq >/dev/null 2>&1; then
  echo "jq not found: skipped settings.json merge, file left unchanged." >&2
else
  # Union on permissions.deny so deny rules already on this machine are kept.
  # Other template keys overwrite; keys absent from the template are kept.
  tmp="$(mktemp)"
  if jq --slurpfile tpl "$template" '
      ($tpl[0] | del(.permissions)) as $overrides
      | (.permissions.deny // []) as $existing
      | . * $overrides
      | .enabledPlugins = $tpl[0].enabledPlugins
      | .permissions.deny = ($existing + $tpl[0].permissions.deny | unique)
    ' "$settings" > "$tmp"; then
    mv "$tmp" "$settings"
  else
    rm -f "$tmp"
    echo "Could not merge settings.json: file left unchanged." >&2
  fi
fi

# Runs after the settings merge so a failed download does not block the configuration above.
npx -y skills@latest add mattpocock/skills -g -a claude-code -s "${MATT_POCOCK_SKILLS[@]}" --copy -y
# Git does not track empty folders, so .agents/skills is absent when the repo has no skills of its own.
if [ -d "$src/../.agents/skills" ]; then
  cp -R "$src/../.agents/skills/." "$dest/skills/"
fi

find "$dest/CLAUDE.md" "$dest/statusline.sh" "$dest/rules" "$dest/skills" -type f
[ -f "$settings" ] && echo "$settings"
