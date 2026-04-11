$ErrorActionPreference = "Stop"

Write-Host "Building frontend with Lustre..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\..\frontend"
gleam run -m lustre/dev build app
Pop-Location

Write-Host "Starting backend server..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\..\backend"
gleam run
Pop-Location
