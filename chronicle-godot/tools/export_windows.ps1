param(
    [string]$Godot = 'Godot_v4.6.3-stable_win64_console.exe',
    [string]$OutputDirectory = (Join-Path $PSScriptRoot '..\..\builds\h1-windows')
)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
& python (Join-Path $PSScriptRoot 'check_art_assets.py')
if ($LASTEXITCODE -ne 0) { throw 'Art asset validation failed.' }
$output = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force -Path $output | Out-Null
$engine = (Get-Command $Godot -ErrorAction Stop).Source
$stdout = Join-Path $output 'export.stdout.log'
$stderr = Join-Path $output 'export.stderr.log'
& $engine --headless --path $project --export-release 'Chronicle Windows H1' (Join-Path $output 'Chronicle.exe') 1> $stdout 2> $stderr
$exportExit = $LASTEXITCODE
$errors = @(Select-String -LiteralPath $stderr -Pattern '^(ERROR:|SCRIPT ERROR:)')
if ($exportExit -ne 0 -or $errors.Count -gt 0) {
    throw "Windows export failed (exit $exportExit); see $stderr"
}
foreach ($file in @('Chronicle.exe', 'Chronicle.pck')) {
    if (-not (Test-Path -LiteralPath (Join-Path $output $file))) { throw "Missing $file" }
}
$smokeLog = Join-Path $output 'startup_smoke.log'
& (Join-Path $output 'Chronicle.exe') --headless --log-file $smokeLog -- --startup-smoke | Out-Null
$smokeExit = $LASTEXITCODE
$smokeText = Get-Content -LiteralPath $smokeLog -Encoding UTF8 -Raw
if ($smokeExit -ne 0 -or $smokeText -match '(?m)^(ERROR:|SCRIPT ERROR:)' -or $smokeText -notmatch 'CHRONICLE_WORLD_READY') {
    throw "Standalone startup failed despite export status; see $smokeLog"
}
Copy-Item -LiteralPath (Join-Path $project 'texts\build\H1_WINDOWS_README.md') -Destination (Join-Path $output 'README.md')
Copy-Item -LiteralPath (Join-Path $project 'texts\build\RF6_FIRST_EXPERIENCE_REVIEW.md') -Destination (Join-Path $output 'FIRST_EXPERIENCE_REVIEW.md')
Copy-Item -LiteralPath (Join-Path $project 'texts\build\MirrorTrial.cmd') -Destination (Join-Path $output 'MirrorTrial.cmd')
Copy-Item -LiteralPath (Join-Path $project 'art\environments\ASSET_PROVENANCE.md') -Destination (Join-Path $output 'ASSET_PROVENANCE.md')
Copy-Item -LiteralPath (Join-Path $project 'art\environments\ECHO_PORT_PROVENANCE.md') -Destination (Join-Path $output 'ECHO_PORT_PROVENANCE.md')
Copy-Item -LiteralPath (Join-Path $project 'art\PIXEL_ASSET_PROVENANCE.md') -Destination (Join-Path $output 'PIXEL_ASSET_PROVENANCE.md')
Copy-Item -LiteralPath (Join-Path $project 'art\environments\JOURNEY_PIXEL_PROVENANCE.md') -Destination (Join-Path $output 'JOURNEY_PIXEL_PROVENANCE.md')
Copy-Item -LiteralPath (Join-Path $project 'art\PIXEL_ART_DIRECTION.md') -Destination (Join-Path $output 'PIXEL_ART_DIRECTION.md')
Copy-Item -LiteralPath (Join-Path $project 'art\licensed_temporary\life_in_adventure\PROVENANCE.md') -Destination (Join-Path $output 'TEMPORARY_LICENSED_ART.md')
Copy-Item -LiteralPath (Join-Path $project 'art\audio\PROVENANCE.md') -Destination (Join-Path $output 'AUDIO_PROVENANCE.md')
Copy-Item -LiteralPath (Join-Path $project 'art\fonts\SOURCE_HAN_SERIF_LICENSE.txt') -Destination (Join-Path $output 'SOURCE_HAN_SERIF_LICENSE.txt')
Copy-Item -LiteralPath (Join-Path $project 'texts\build\GODOT_COPYRIGHT.txt') -Destination (Join-Path $output 'GODOT_COPYRIGHT.txt')
$manifest = [ordered]@{
    createdUtc = [DateTime]::UtcNow.ToString('o')
    sourceCommit = (& git -C $project rev-parse HEAD)
    sourceDirty = [bool](& git -C $project status --porcelain)
    kind = 'Internal world prototype, not a submission candidate'
    files = @(Get-ChildItem -LiteralPath $output -File | Where-Object { $_.Extension -in @('.exe', '.pck') } | ForEach-Object {
        @{ name = $_.Name; bytes = $_.Length; sha256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash }
    })
}
$manifest | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $output 'build_manifest.json') -Encoding UTF8
Write-Output "Windows package: $output"
