# Script for Windows PowerShell
# Copies AGENTS.md and extensions\ from this repo's .pi\agent into %USERPROFILE%\.pi\agent,
# then downloads Matt Pocock's skills with `npx skills` into %USERPROFILE%\.pi\agent\skills.
# Also copies this repo's own skills from .agents\skills into %USERPROFILE%\.pi\agent\skills.
# Overwrites AGENTS.md and same-named files under extensions\ and skills\ in %USERPROFILE%\.pi\agent.
# Requires Node.js (npx), Git for Windows and network access. Pi and llama.cpp must be installed separately.
$ErrorActionPreference = "Stop"

$skills = @(
    "code-review", "codebase-design", "diagnosing-bugs", "domain-modeling", "grill-me", "grill-with-docs",
    "grilling", "handoff", "implement", "implement-spec", "improve-codebase-architecture", "prototype",
    "research", "retro", "setup-matt-pocock-skills", "tdd", "teach", "to-spec", "to-tickets", "triage",
    "wayfinder", "writing-for-agents"
)

# Resolve the source from the script location so it works from any directory.
$src = Join-Path $PSScriptRoot "agent"
$dest = Join-Path $env:USERPROFILE ".pi\agent"

New-Item -ItemType Directory -Force -Path "$dest\extensions", "$dest\skills" | Out-Null
Copy-Item -Path "$src\AGENTS.md" -Destination $dest -Force
Copy-Item -Path "$src\extensions\*" -Destination "$dest\extensions" -Recurse -Force

# `npx skills` cannot target .pi\agent, so install into a temporary project and copy from there.
$staging = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
New-Item -ItemType Directory -Path $staging | Out-Null
try {
    Push-Location $staging
    try {
        npx -y skills@latest add mattpocock/skills -a pi -s $skills --copy -y
        # $ErrorActionPreference does not cover native commands.
        if ($LASTEXITCODE -ne 0) { throw "npx skills failed with exit code $LASTEXITCODE" }
    } finally {
        Pop-Location
    }
    Copy-Item -Path "$staging\.agents\skills\*" -Destination "$dest\skills" -Recurse -Force
} finally {
    Remove-Item -Path $staging -Recurse -Force
}
# Git does not track empty folders, so .agents\skills is absent when the repo has no skills of its own.
if (Test-Path "$src\..\..\.agents\skills") {
    Copy-Item -Path "$src\..\..\.agents\skills\*" -Destination "$dest\skills" -Recurse -Force
}

Get-ChildItem -Recurse -File "$dest\AGENTS.md", "$dest\extensions", "$dest\skills" | Select-Object -ExpandProperty FullName
