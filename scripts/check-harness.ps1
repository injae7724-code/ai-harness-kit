# Harness integrity checker for ai-harness-kit.
# Runs on Windows PowerShell 5.1, PowerShell 7+ (pwsh), and GitHub Actions (ubuntu-latest pwsh).
# Keep this file ASCII-only (Windows PowerShell 5.1 misreads BOM-less UTF-8).
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File scripts\check-harness.ps1
#   pwsh scripts/check-harness.ps1
#
# Checks:
#   1) .agents/skills/*/SKILL.md: frontmatter name/description, non-empty body, unique names
#   2) Every skill folder is listed in AGENTS.md
#   3) Core docs exist, have a '# ' heading, and their backticked repo paths resolve
#   4) memory/*.md frontmatter (name, description)
#   5) Secret patterns in tracked text files
#   6) Warning: memory/lessons.md lines not yet applied

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object Text.UTF8Encoding($false)
$errors = New-Object System.Collections.Generic.List[string]
$warns  = New-Object System.Collections.Generic.List[string]

function Add-Err([string]$msg)  { $script:errors.Add($msg) }
function Add-Warn([string]$msg) { $script:warns.Add($msg) }
function Read-Utf8([string]$path) { return [IO.File]::ReadAllText($path, $utf8) }
function Get-Rel([string]$full) { return $full.Substring($repo.Length + 1).Replace('\', '/') }

# Returns @{ Ok; Name; Desc; Body } for a markdown file with YAML frontmatter
function Read-Frontmatter([string]$path) {
    $txt = Read-Utf8 $path
    if ($txt -notmatch '(?s)^---\r?\n(.*?)\r?\n---(.*)$') { return @{ Ok = $false } }
    $fm = $Matches[1]
    $body = $Matches[2].Trim()
    $name = $null
    $desc = $null
    if ($fm -match '(?m)^name:[ \t]*(.*)$') { $name = $Matches[1].Trim().Trim('"', "'") }
    if ($fm -match '(?m)^description:[ \t]*(.*)$') { $desc = $Matches[1].Trim().Trim('"', "'") }
    return @{ Ok = $true; Name = $name; Desc = $desc; Body = $body }
}

# 1) Skills
$skillRoot = Join-Path (Join-Path $repo '.agents') 'skills'
$skillDirs = @()
$seenSkills = @{}
if (-not (Test-Path $skillRoot)) {
    Add-Err '.agents/skills directory is missing.'
} else {
    $skillDirs = @(Get-ChildItem $skillRoot -Directory)
    foreach ($dir in $skillDirs) {
        $sm = Join-Path $dir.FullName 'SKILL.md'
        if (-not (Test-Path $sm)) { Add-Err ".agents/skills/$($dir.Name)/SKILL.md is missing."; continue }
        $f = Read-Frontmatter $sm
        if (-not $f.Ok) { Add-Err ".agents/skills/$($dir.Name)/SKILL.md has no YAML frontmatter."; continue }
        if ([string]::IsNullOrWhiteSpace($f.Name)) {
            Add-Err ".agents/skills/$($dir.Name)/SKILL.md frontmatter missing name."
        } else {
            if ($seenSkills.ContainsKey($f.Name)) {
                Add-Err "Duplicate skill name '$($f.Name)' in $($dir.Name) and $($seenSkills[$f.Name])."
            } else {
                $seenSkills[$f.Name] = $dir.Name
            }
            if ($f.Name -ne $dir.Name) {
                Add-Warn ".agents/skills/$($dir.Name)/SKILL.md name '$($f.Name)' differs from its folder name."
            }
        }
        if ([string]::IsNullOrWhiteSpace($f.Desc)) {
            Add-Err ".agents/skills/$($dir.Name)/SKILL.md frontmatter missing description."
        }
        if ([string]::IsNullOrWhiteSpace($f.Body)) {
            Add-Err ".agents/skills/$($dir.Name)/SKILL.md has empty body."
        }
    }
}

# 2) Every skill is listed in AGENTS.md
$agentsPath = Join-Path $repo 'AGENTS.md'
if (Test-Path $agentsPath) {
    $agentsText = Read-Utf8 $agentsPath
    foreach ($dir in $skillDirs) {
        if ($agentsText -notmatch ('(?m)\|\s*`?' + [regex]::Escape($dir.Name) + '`?\s*\|')) {
            Add-Err "Skill '$($dir.Name)' is not listed in the AGENTS.md skill table."
        }
    }
}

# 3) Core docs: existence, heading, and backticked path references
$coreDocs = @('AGENTS.md', 'CLAUDE.md', 'GEMINI.md', 'README.md', 'copilot/m365-instructions.md', 'docs/review-criteria.md')
$pathRegex = '`((?:docs|scripts|memory|copilot|\.agents|\.github)/[A-Za-z0-9_.\-/]+)`'
$docsToScan = New-Object System.Collections.Generic.List[string]
foreach ($d in $coreDocs) { $docsToScan.Add($d) }
foreach ($dir in $skillDirs) { $docsToScan.Add(".agents/skills/$($dir.Name)/SKILL.md") }
foreach ($doc in $docsToScan) {
    $full = Join-Path $repo $doc
    if (-not (Test-Path $full)) {
        if ($coreDocs -contains $doc) { Add-Err "Required core doc is missing: $doc." }
        continue
    }
    $txt = Read-Utf8 $full
    if (($coreDocs -contains $doc) -and ($txt -notmatch '(?m)^#\s+\S+')) {
        Add-Err "Core doc is missing a top-level '# ' heading: $doc."
    }
    foreach ($m in [regex]::Matches($txt, $pathRegex)) {
        $ref = $m.Groups[1].Value.TrimEnd('/')
        if ($ref -match '[\*\[\]\{\}<>]' -or $ref.EndsWith('...')) { continue }
        $target = Join-Path $repo ($ref.Replace('/', [IO.Path]::DirectorySeparatorChar))
        if (-not (Test-Path $target)) {
            Add-Err "Broken path reference '$ref' in $doc."
        }
    }
}

# 4) memory/*.md frontmatter
$memRoot = Join-Path $repo 'memory'
if (Test-Path $memRoot) {
    foreach ($mf in Get-ChildItem $memRoot -Recurse -File -Filter '*.md') {
        $rel = Get-Rel $mf.FullName
        $f = Read-Frontmatter $mf.FullName
        if (-not $f.Ok) { Add-Err "$rel is missing YAML frontmatter with name and description."; continue }
        if ([string]::IsNullOrWhiteSpace($f.Name)) { Add-Err "$rel frontmatter is missing name." }
        if ([string]::IsNullOrWhiteSpace($f.Desc)) { Add-Err "$rel frontmatter is missing description." }
    }
}

# 5) Secret patterns across repo text files
$secretPatterns = @(
    @{ Label = 'GitHub token (gh*)';         Regex = '\bgh[pousr]_[A-Za-z0-9_]{36,}\b' },
    @{ Label = 'GitHub fine-grained PAT';    Regex = '\bgithub_pat_[A-Za-z0-9_]{22,}\b' },
    @{ Label = 'API key (sk-*)';             Regex = '\bsk-(?:proj-|ant-)?[A-Za-z0-9_\-]{20,}\b' },
    @{ Label = 'Google API key (AIza*)';     Regex = '\bAIza[0-9A-Za-z_\-]{35}\b' },
    @{ Label = 'Slack token (xox*)';         Regex = '\bxox[baprs]-[0-9A-Za-z\-]{10,}\b' },
    @{ Label = 'AWS access key';             Regex = '\bAKIA[0-9A-Z]{16}\b' },
    @{ Label = 'Private key block';          Regex = '-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----' }
)
$scanExts = @('.md', '.txt', '.json', '.yml', '.yaml', '.ps1', '.sh', '.py', '.js', '.html')
$files = Get-ChildItem $repo -Recurse -File | Where-Object {
    $rel = Get-Rel $_.FullName
    ($_.Extension -in $scanExts) -and ($rel -notmatch '^(?:\.git/|node_modules/|\.claude/)')
}
foreach ($file in $files) {
    $rel = Get-Rel $file.FullName
    if ($rel -eq 'scripts/check-harness.ps1') { continue }
    $txt = Read-Utf8 $file.FullName
    foreach ($sp in $secretPatterns) {
        if ($txt -match $sp.Regex) { Add-Err "Secret-like pattern ($($sp.Label)) detected in $rel." }
    }
}

# 6) Warning: lessons not yet applied
$lessonsPath = Join-Path $memRoot 'lessons.md'
if (Test-Path $lessonsPath) {
    $arrow = [string][char]0x2192
    $lines = (Read-Utf8 $lessonsPath) -split '\r?\n'
    $unapplied = @($lines | Where-Object { $_ -match '^- \d{4}-\d{2}-\d{2} \|' -and ($_.IndexOf($arrow) -lt 0) -and ($_ -notmatch '->') })
    if ($unapplied.Count -gt 0) {
        Add-Warn "memory/lessons.md has $($unapplied.Count) lesson(s) not yet applied."
    }
}

# Summary
foreach ($w in $warns) { Write-Output "[WARN] $w" }
if ($errors.Count -gt 0) {
    foreach ($e in $errors) { Write-Output "[FAIL] $e" }
    Write-Output "Harness check FAILED ($($errors.Count) error(s), $($warns.Count) warning(s))."
    exit 1
}
Write-Output "Harness check PASSED (0 errors, $($warns.Count) warning(s))."
exit 0
