param(
  [string]$Mode = "build"  # "build" or "dev"
)

$ErrorActionPreference = "Stop"

Write-Host "Building frontend with Lustre..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\..\frontend"
gleam run -m lustre/dev build app
Pop-Location

if ($Mode -eq "dev") {
  Write-Host "Starting backend server..." -ForegroundColor Cyan
  Push-Location "$PSScriptRoot\..\backend"
  gleam run
  Pop-Location
} else {
  Write-Host "Frontend built successfully!" -ForegroundColor Green
  Write-Host "To run the backend: cd backend && gleam run" -ForegroundColor Green
}