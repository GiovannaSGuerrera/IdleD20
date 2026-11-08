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
Invoke-Godot --script res://tests/smoke.gd
if ($Export) {
    $output = Join-Path $project 'build/D20Idle.exe'
    New-Item -Force -ItemType Directory (Split-Path $output) | Out-Null
    Invoke-Godot --export-release 'Windows Desktop' $output
    if (!(Test-Path -LiteralPath $output)) { throw "Missing Windows executable" }
}
