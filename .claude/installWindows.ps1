# Script for Windows PowerShell
# Copies CLAUDE.md, statusline.sh, and rules\ from this repo's .claude into %USERPROFILE%\.claude.
# Downloads Matt Pocock's skills with `npx skills` into %USERPROFILE%\.claude\skills, then copies this repo's own skills from .agents\skills there.
# Overwrites %USERPROFILE%\.claude\CLAUDE.md, statusline.sh, and same-named files under rules\ and skills\.
# Requires Node.js (npx), Git for Windows and network access.
# Creates %USERPROFILE%\.claude\settings.json from settings.template.json, or merges the template into it:
# template scalars and enabledPlugins overwrite, permissions.deny is a union, other keys are kept.
$ErrorActionPreference = "Stop"

$mattPocockSkills = @(
    "code-review", "codebase-design", "diagnosing-bugs", "domain-modeling", "grill-me", "grill-with-docs",
    "grilling", "handoff", "implement", "implement-spec", "improve-codebase-architecture", "prototype",
    "research", "retro", "setup-matt-pocock-skills", "tdd", "teach", "to-spec", "to-tickets", "triage",
    "wayfinder", "writing-for-agents"
)

# Resolve the source from the script location so it works from any directory.
$src = $PSScriptRoot
$dest = Join-Path $env:USERPROFILE ".claude"

New-Item -ItemType Directory -Force -Path "$dest\rules", "$dest\skills" | Out-Null
Copy-Item -Path "$src\CLAUDE.md" -Destination $dest -Force
Copy-Item -Path "$src\statusline.sh" -Destination $dest -Force
Copy-Item -Path "$src\rules\*" -Destination "$dest\rules" -Recurse -Force

$template = Join-Path $src "settings.template.json"
$settings = Join-Path $dest "settings.json"

if (-not (Test-Path $settings)) {
    Copy-Item -Path $template -Destination $settings
} else {
    try {
        $tpl = Get-Content -Raw $template | ConvertFrom-Json
        $cur = Get-Content -Raw $settings | ConvertFrom-Json

        foreach ($prop in $tpl.PSObject.Properties) {
            if ($prop.Name -eq "permissions") { continue }
            Add-Member -InputObject $cur -NotePropertyName $prop.Name -NotePropertyValue $prop.Value -Force
        }

        # Union, not overwrite, so deny rules already on this machine are kept.
        if (-not $cur.permissions) {
            Add-Member -InputObject $cur -NotePropertyName "permissions" -NotePropertyValue ([pscustomobject]@{}) -Force
        }
        $deny = @(@($cur.permissions.deny) + @($tpl.permissions.deny)) | Where-Object { $_ } | Select-Object -Unique
        Add-Member -InputObject $cur.permissions -NotePropertyName "deny" -NotePropertyValue @($deny) -Force

        # WriteAllText avoids the BOM that Windows PowerShell 5.1 adds with Set-Content -Encoding UTF8.
        $json = $cur | ConvertTo-Json -Depth 100
        [System.IO.File]::WriteAllText($settings, $json, (New-Object System.Text.UTF8Encoding $false))
    } catch {
        Write-Warning "Skipped settings.json merge, file left unchanged: $_"
    }
}

# Runs after the settings merge so a failed download does not block the configuration above.
npx -y skills@latest add mattpocock/skills -g -a claude-code -s $mattPocockSkills --copy -y
# $ErrorActionPreference does not cover native commands.
if ($LASTEXITCODE -ne 0) { throw "npx skills failed with exit code $LASTEXITCODE" }
# Git does not track empty folders, so .agents\skills is absent when the repo has no skills of its own.
if (Test-Path "$src\..\.agents\skills") {
    Copy-Item -Path "$src\..\.agents\skills\*" -Destination "$dest\skills" -Recurse -Force
}

Get-ChildItem -Recurse -File "$dest\CLAUDE.md", "$dest\statusline.sh", "$dest\rules", "$dest\skills" | Select-Object -ExpandProperty FullName
if (Test-Path $settings) { $settings }
