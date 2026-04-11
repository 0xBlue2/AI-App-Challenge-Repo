$ErrorActionPreference = "Stop"

Write-Host "Building frontend..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\..\frontend"
gleam build
Pop-Location

Write-Host "Copying frontend build to backend static directory..." -ForegroundColor Cyan
Copy-Item -Path "$PSScriptRoot\..\frontend\build\*" -Destination "$PSScriptRoot\..\backend\priv\static\" -Recurse -Force

Write-Host "Done. Run: cd backend && gleam run" -ForegroundColor Green
