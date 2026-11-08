param([switch]$Export)
$ErrorActionPreference = 'Stop'
$project = Split-Path $PSScriptRoot -Parent
$godot = Join-Path $project '.tools/godot/Godot_v4.7.2-stable_win64_console.exe'
function Invoke-Godot {
    & $godot --headless --path $project @args
    if ($LASTEXITCODE -ne 0) { throw "Godot exited with code $LASTEXITCODE" }
}
Invoke-Godot --editor --import
Invoke-Godot --script res://tests/combat.gd
$env:D20_TEST_SAVE = Join-Path $project ('.tools/test-save-' + [guid]::NewGuid())
Invoke-Godot --script res://tests/campaign.gd
$env:D20_SMOKE_SAVE = Join-Path $project ('.tools/smoke-save-' + [guid]::NewGuid())
try {
    Invoke-Godot --script res://tests/smoke.gd
} finally {
    foreach ($suffix in '', '.bak', '.tmp') {
        $testFile = $env:D20_SMOKE_SAVE + $suffix
        if (Test-Path -LiteralPath $testFile) { Remove-Item -LiteralPath $testFile }
    }
}
if ($Export) {
    $output = Join-Path $project 'builds/windows/D20IdleGame.exe'
    New-Item -Force -ItemType Directory (Split-Path $output) | Out-Null
    Invoke-Godot --export-release 'Windows Desktop' $output
    if (!(Test-Path -LiteralPath $output)) { throw "Missing Windows executable" }
}
