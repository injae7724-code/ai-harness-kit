# Link .agents/skills/<name> into .claude/skills/<name> so Claude Code can load them.
# Codex and Antigravity read AGENTS.md and .agents/skills directly and need no links.
# Only links (junctions/symlinks) are replaced; real folders are never touched.
# Keep this file ASCII-only (Windows PowerShell 5.1 misreads BOM-less UTF-8).
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File scripts\link-skills.ps1          # create or repair links in <repo>\.claude\skills
#   powershell -ExecutionPolicy Bypass -File scripts\link-skills.ps1 -User    # link into ~\.claude\skills instead
#   powershell -ExecutionPolicy Bypass -File scripts\link-skills.ps1 -Check   # report only, exit 1 on problems

param(
    [switch]$Check,
    [switch]$User,
    [string]$Repo = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'
$src = Join-Path $Repo '.agents/skills'
if ($User) {
    $homeDir = if ($env:USERPROFILE) { $env:USERPROFILE } else { $env:HOME }
    $dst = Join-Path (Join-Path $homeDir '.claude') 'skills'
} else {
    $dst = Join-Path (Join-Path $Repo '.claude') 'skills'
}
$bad = 0

if (-not (Test-Path $dst)) {
    if ($Check) { Write-Output "[FAIL] missing folder $dst"; exit 1 }
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
}

foreach ($s in Get-ChildItem $src -Directory) {
    $link = Join-Path $dst $s.Name
    $item = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
    if ($item) {
        if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            Write-Output "[FAIL] $($s.Name): a real folder is in the way, left untouched"
            $bad++
            continue
        }
        $target = [string](@($item.Target)[0])
        if ($target.TrimEnd('\', '/') -eq $s.FullName.TrimEnd('\', '/')) {
            Write-Output "[ OK ] $($s.Name)"
            continue
        }
        if ($Check) { Write-Output "[FAIL] $($s.Name) -> $target"; $bad++; continue }
        # Removes the link itself, never the target contents
        $item.Delete()
    } elseif ($Check) {
        Write-Output "[FAIL] $($s.Name): not linked"
        $bad++
        continue
    }
    $isWin = ($env:OS -eq 'Windows_NT')
    $type = if ($isWin) { 'Junction' } else { 'SymbolicLink' }
    New-Item -ItemType $type -Path $link -Target $s.FullName | Out-Null
    Write-Output "[LINK] $($s.Name) -> $($s.FullName)"
}

if ($bad -gt 0) { exit 1 }
exit 0
