param(
    [string]$Device = "chrome",
    [switch]$KeepSupabaseRunning
)

$ErrorActionPreference = "Stop"
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
    throw "Node.js and npm are required. Install them, then run this script again."
}
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "Flutter is not on PATH. Open a terminal where the Flutter command works."
}
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw "Docker Desktop is required. Install and start Docker Desktop, then retry."
}

$null = & docker info --format '{{.ServerVersion}}' 2>$null
if ($LASTEXITCODE -ne 0) {
    throw "Docker Engine is not running. Start Docker Desktop, wait for it to finish starting, then retry."
}

$stopSupabaseOnExit = -not $KeepSupabaseRunning
try {
    Write-Host "Starting the local Supabase backend..."
    $null = & npx supabase start 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Supabase could not start. Check that Docker Desktop is running and try again."
    }

    $statusJson = & npx supabase status --output json 2>$null | Out-String
    if ($LASTEXITCODE -ne 0) {
        throw "Could not read local Supabase settings after startup."
    }

    try {
        $supabaseStatus = $statusJson | ConvertFrom-Json
    }
    catch {
        throw "Supabase returned settings in an unexpected format."
    }

    if ([string]::IsNullOrWhiteSpace($supabaseStatus.API_URL) -or
        [string]::IsNullOrWhiteSpace($supabaseStatus.PUBLISHABLE_KEY)) {
        throw "Local Supabase did not provide its API URL and publishable key."
    }

    Write-Host "Launching Unisigner on '$Device'. Local keys are passed to Flutter without being printed."
    $flutterArguments = @(
        "run",
        "-d", $Device,
        "--dart-define=SUPABASE_URL=$($supabaseStatus.API_URL)",
        "--dart-define=SUPABASE_PUBLISHABLE_KEY=$($supabaseStatus.PUBLISHABLE_KEY)"
    )
    & flutter @flutterArguments
    $flutterExitCode = $LASTEXITCODE
}
finally {
    if ($stopSupabaseOnExit) {
        Write-Host "Stopping the local Supabase backend..."
        $null = & npx supabase stop 2>&1
    }
}

if ($null -ne $flutterExitCode -and $flutterExitCode -ne 0) {
    throw "Flutter exited with code $flutterExitCode."
}
