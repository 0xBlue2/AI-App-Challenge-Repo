$ErrorActionPreference = "Stop"

Write-Host "Building frontend (Gleam -> JS)..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\..\frontend"
gleam deps download
gleam build

$devJsRoot = Join-Path (Get-Location) "build\dev\javascript"
$buildRoot = Join-Path (Get-Location) "build\dev\javascript\ai_app_challenge_frontend"
$entry = Join-Path $buildRoot "ai_app_challenge_frontend.mjs"
$lustreRoot = Join-Path (Get-Location) "build\dev\javascript\lustre"

if (!(Test-Path $entry)) {
  throw "Expected compiled entry not found: $entry"
}

Write-Host "Copying compiled modules into backend priv/static..." -ForegroundColor Cyan
$dest = Join-Path $PSScriptRoot "..\backend\priv\static"
New-Item -ItemType Directory -Force -Path $dest | Out-Null

# Copy the full dev JS tree so module imports like /prelude.mjs and /gleam_stdlib/* resolve.
if (!(Test-Path $devJsRoot)) {
  throw "Expected dev javascript output not found: $devJsRoot"
}
Copy-Item -Force -Recurse -Path (Join-Path $devJsRoot "*") -Destination $dest

# Copy entire module directory so relative imports keep working.
Copy-Item -Force -Recurse -Path (Join-Path $buildRoot "*") -Destination $dest

# Copy Lustre runtime modules so /lustre/* imports resolve in the browser.
if (!(Test-Path $lustreRoot)) {
  throw "Expected Lustre build output not found: $lustreRoot"
}
Copy-Item -Force -Recurse -Path $lustreRoot -Destination (Join-Path $dest "lustre")

# Provide a stable URL for the backend HTML shell.
Copy-Item -Force -Path $entry -Destination (Join-Path $dest "app.js")

# Boot module: ES modules don't auto-run exported `main()`.
$boot = @"
import { main } from "./app.js";
main();
"@
Set-Content -Encoding UTF8 -Path (Join-Path $dest "boot.js") -Value $boot

Pop-Location
Write-Host "Done. Start backend and open http://localhost:8000/survey" -ForegroundColor Green

