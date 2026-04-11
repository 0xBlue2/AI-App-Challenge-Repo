$ErrorActionPreference = "Stop"

Write-Host "Building static HTML from questions.txt..." -ForegroundColor Cyan
Push-Location "$PSScriptRoot\..\backend"
gleam deps download
gleam run -m build
Pop-Location

Write-Host "Done. Start backend and open http://localhost:8000/survey" -ForegroundColor Green
