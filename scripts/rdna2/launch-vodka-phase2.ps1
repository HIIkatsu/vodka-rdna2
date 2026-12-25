$ErrorActionPreference = "Stop"

$installDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$launcherExe = Join-Path $installDir "vodka-launcher.exe"

if (-not (Test-Path -LiteralPath $launcherExe)) {
    throw "vodka-launcher.exe not found at: $launcherExe"
}

if (Get-Process -Name vodka -ErrorAction SilentlyContinue) {
    Write-Warning "vodka.exe is already running. Close the game first so new env vars apply."
    exit 1
}

$existingLauncher = Get-Process -Name vodka-launcher -ErrorAction SilentlyContinue
if ($existingLauncher) {
    Write-Host "Stopping existing vodka-launcher so new instance inherits Phase 2 env vars..."
    $existingLauncher | Stop-Process -Force
    Start-Sleep -Milliseconds 700
}

# Verified safe Phase 2 pass-through variables for VODKA v0.9.2 on RX 6600 8 GB
$phase2Env = [ordered]@{
    "LARP_ALIAS_TILED"          = "1"
    "LARP_PRESENT_MAX_INFLIGHT" = "2"
    "LARP_RT_SCOPED_BARRIERS"   = "1"
    "LARP_COPY_SLAB_BUDGET"     = "1"
    "LARP_RESIDENCY_IDLE_LOW"   = "1"
    "LARP_ARENA_KEEP"           = "512"
}

# Explicitly use ProcessStartInfo with UseShellExecute = $false so Windows
# is GUARANTEED to pass the modified environment block into vodka-launcher.exe
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $launcherExe
$psi.WorkingDirectory = $installDir
$psi.UseShellExecute = $false
foreach ($kv in $phase2Env.GetEnumerator()) {
    $psi.EnvironmentVariables[$kv.Key] = $kv.Value
    Set-Item -Path ("Env:" + $kv.Key) -Value $kv.Value
}

Write-Host "Phase 2 RX 6600 env vars injected into vodka-launcher:"
foreach ($kv in $phase2Env.GetEnumerator()) {
    Write-Host ("  {0}={1}" -f $kv.Key, $psi.EnvironmentVariables[$kv.Key])
}

$proc = [System.Diagnostics.Process]::Start($psi)
if (-not $proc) { throw "Failed to start vodka-launcher.exe" }
Write-Host "vodka-launcher started (PID $($proc.Id)) with verified Phase 2 env block."
Write-Host "Check launcher.log after launch for: LARP_COPY_SLAB_BUDGET on=true"
