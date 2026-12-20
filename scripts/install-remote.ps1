$ErrorActionPreference = "Stop"

$zipUrl = "https://github.com/ahmadimran2001/Ownwords/archive/refs/heads/main.zip"
$tmp = Join-Path $env:TEMP ("ownwords-install-" + [guid]::NewGuid().ToString("N"))
$zip = Join-Path $tmp "ownwords.zip"

Write-Host "ownwords installer"
Write-Host "Downloading the skill..."
New-Item -ItemType Directory -Path $tmp | Out-Null

try {
    Invoke-WebRequest -Uri $zipUrl -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    $root = Get-ChildItem $tmp -Directory | Where-Object { $_.Name -like "Ownwords-*" } | Select-Object -First 1
    if (-not $root) {
        throw "The downloaded package did not contain the Ownwords folder."
    }
    $installer = Join-Path $root.FullName "scripts\install.ps1"
    if (-not (Test-Path $installer)) {
        throw "The downloaded package is missing scripts\install.ps1."
    }
    & $installer @args
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}
finally {
    if (Test-Path $tmp) {
        Remove-Item -Recurse -Force $tmp
    }
}
