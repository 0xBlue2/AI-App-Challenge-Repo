# ai_app_challenge

Student Readiness Inventory survey application built with Gleam.

## Quick Start

### Build
```powershell
.\scripts\build_frontend.ps1
```

This generates static HTML from `questions.txt` and prepares the backend for running.

### Run
```bash
cd backend
gleam run
```

Then open `http://localhost:8000/survey`.

## Architecture

**Backend only** (no separate frontend build step needed):

- **Backend** (`backend/`): Erlang/BEAM server with Wisp framework
  - Reads `questions.txt` at build-time
  - Generates survey HTML using Lustre elements
  - Serves pre-generated HTML files
  - Receives form submissions and logs them
  
- **Root project** (`src/`): Shared utilities (questions parser)
  - Contains `questions_parser.gleam` for parsing question format
  - Used by backend at build-time

- **Questions source** (`questions.txt`): Single source of truth
  - Plain text format with question definitions
  - Edit this to change survey questions

## Development

```sh
# Root project tests
gleam test

# Backend build
cd backend
gleam build

# Backend tests
gleam test

# Backend server
gleam run
```

## Graceful shutdown (dev)

When the backend starts it prints a one-time **Quit URL**. Open it in a browser (or `Invoke-WebRequest` it) to stop the server gracefully.

See [AGENTS.md](./AGENTS.md) for comprehensive development documentation.
