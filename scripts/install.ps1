param(
    [switch]$Uninstall,
    [switch]$DryRun,
    [string]$HomeDir = ""
)

$ErrorActionPreference = "Stop"
$SkillName = "ownwords"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Source = Join-Path $RepoRoot "skills\$SkillName"
$DetectRealMachine = -not $HomeDir -and -not $env:OWNWORDS_HOME

if (-not $HomeDir) {
    if ($env:OWNWORDS_HOME) { $HomeDir = $env:OWNWORDS_HOME }
    else { $HomeDir = $env:USERPROFILE }
}

function Test-AnyPath {
    param([string[]]$Paths)
    foreach ($path in $Paths) {
        if ($path -and (Test-Path $path)) { return $true }
    }
    return $false
}

function Test-CommandName {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Test-StartMenuName {
    param([string]$Pattern)
    if (-not $DetectRealMachine) { return $false }
    $roots = @(
        (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"),
        (Join-Path $env:ProgramData "Microsoft\Windows\Start Menu\Programs")
    )
    foreach ($root in $roots) {
        if (-not (Test-Path $root)) { continue }
        $hit = Get-ChildItem $root -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match $Pattern } |
            Select-Object -First 1
        if ($hit) { return $true }
    }
    return $false
}

function Get-DetectedClients {
    $clients = [ordered]@{
        Cursor = $false
        Claude = $false
        "Codex / ChatGPT" = $false
        Gemini = $false
    }

    $clients.Cursor = (Test-AnyPath @(
        (Join-Path $HomeDir ".cursor"),
        $(if ($DetectRealMachine) { Join-Path $env:APPDATA "Cursor" }),
        $(if ($DetectRealMachine) { Join-Path $env:LOCALAPPDATA "Programs\cursor" })
    )) -or ($DetectRealMachine -and (Test-CommandName "cursor")) -or (Test-StartMenuName "Cursor")

    $clients.Claude = (Test-AnyPath @(
        (Join-Path $HomeDir ".claude"),
        $(if ($DetectRealMachine) { Join-Path $env:APPDATA "Claude" }),
        $(if ($DetectRealMachine) { Join-Path $env:LOCALAPPDATA "AnthropicClaude" }),
        $(if ($DetectRealMachine) { Join-Path $env:LOCALAPPDATA "Programs\Claude" })
    )) -or ($DetectRealMachine -and (Test-CommandName "claude")) -or (Test-StartMenuName "Claude")

    $clients["Codex / ChatGPT"] = (Test-AnyPath @(
        (Join-Path $HomeDir ".codex"),
        (Join-Path $HomeDir ".agents"),
        $(if ($DetectRealMachine) { Join-Path $env:LOCALAPPDATA "OpenAI" }),
        $(if ($DetectRealMachine) { Join-Path $env:APPDATA "ChatGPT" }),
        $(if ($DetectRealMachine) { Join-Path $env:LOCALAPPDATA "Programs\ChatGPT" })
    )) -or ($DetectRealMachine -and ((Test-CommandName "codex") -or (Test-CommandName "chatgpt"))) -or (Test-StartMenuName "Codex|ChatGPT")

    $clients.Gemini = (Test-AnyPath @(
        (Join-Path $HomeDir ".gemini")
    )) -or ($DetectRealMachine -and (Test-CommandName "gemini")) -or (Test-StartMenuName "Gemini")

    return $clients
}

function Get-InstallDestinations {
    param($Clients)

    $dests = New-Object System.Collections.Generic.List[string]

    if ($Clients.Cursor) {
        $dests.Add((Join-Path $HomeDir ".cursor\skills\$SkillName"))
        $dests.Add((Join-Path $HomeDir ".agents\skills\$SkillName"))
    }
    if ($Clients.Claude) {
        $dests.Add((Join-Path $HomeDir ".claude\skills\$SkillName"))
    }
    if ($Clients["Codex / ChatGPT"]) {
        $dests.Add((Join-Path $HomeDir ".agents\skills\$SkillName"))
        $dests.Add((Join-Path $HomeDir ".codex\skills\$SkillName"))
    }
    if ($Clients.Gemini) {
        $dests.Add((Join-Path $HomeDir ".gemini\skills\$SkillName"))
        $dests.Add((Join-Path $HomeDir ".agents\skills\$SkillName"))
    }

    return @($dests | Select-Object -Unique)
}

function Get-AllKnownDestinations {
    return @(
        (Join-Path $HomeDir ".cursor\skills\$SkillName"),
        (Join-Path $HomeDir ".claude\skills\$SkillName"),
        (Join-Path $HomeDir ".agents\skills\$SkillName"),
        (Join-Path $HomeDir ".gemini\skills\$SkillName"),
        (Join-Path $HomeDir ".codex\skills\$SkillName")
    )
}

if (-not (Test-Path (Join-Path $Source "SKILL.md"))) {
    Write-Host "The skill files are missing from this download."
    Write-Host "Keep Install ownwords.cmd in the same folder as the skills folder, then run it again."
    exit 1
}

Write-Host "ownwords installer"
Write-Host ""

if ($Uninstall) {
    $removed = $false
    foreach ($dest in Get-AllKnownDestinations) {
        if (-not (Test-Path $dest)) { continue }
        $removed = $true
        if ($DryRun) { Write-Host "Would remove $dest" }
        else {
            Remove-Item -Recurse -Force $dest
            Write-Host "Removed $dest"
        }
    }
    Write-Host ""
    if ($removed) {
        Write-Host "Done. Restart Claude, Codex, ChatGPT, Gemini, or Cursor if they are open."
    } else {
        Write-Host "No installed copies were found."
    }
    exit 0
}

$clients = Get-DetectedClients
Write-Host "Looking for Claude, Codex / ChatGPT, Gemini, and Cursor..."
Write-Host ""
foreach ($name in $clients.Keys) {
    if ($clients[$name]) { Write-Host "Found:     $name" }
    else { Write-Host "Not found: $name" }
}
Write-Host ""

$foundAny = $false
foreach ($name in $clients.Keys) {
    if ($clients[$name]) { $foundAny = $true }
}

if (-not $foundAny) {
    Write-Host "None of those apps were found on this computer."
    Write-Host "Install Claude, Codex / ChatGPT, Gemini, or Cursor, then run this again."
    exit 1
}

$dests = Get-InstallDestinations $clients
Write-Host "Installing the skill into:"
foreach ($dest in $dests) {
    if ($DryRun) {
        Write-Host "  Would install to $dest"
        continue
    }
    $parent = Split-Path -Parent $dest
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    Copy-Item -Recurse -Force $Source $dest
    Write-Host "  $dest"
}

Write-Host ""
Write-Host "Done. Restart the app, then ask: Humanize this:"
exit 0
