# ai_app_challenge

Student Readiness Inventory survey application built with Gleam (full-stack).

## Quick Start

### Build
```bash
# Build frontend
cd frontend && gleam build

# Copy to backend
cp -r frontend/build/* backend/priv/static/

# Or use the build script (Windows)
.\scripts\build_frontend.ps1
```

### Run
```bash
cd backend && gleam run
```

Then open `http://localhost:8000/survey`.

## Architecture

**Full-stack Gleam with separate frontend and backend:**

- **Frontend** (`frontend/`): Lustre interactive UI
  - Built as JavaScript with `gleam build`
  - Fetches questions at runtime via `/api/questions`
  - Renders survey form dynamically
  - Submits form data to `/api/survey`

- **Backend** (`backend/`): Wisp REST API server
  - Serves static frontend files from `priv/static`
  - `GET /api/questions` - Returns questions from `questions.txt` as JSON
  - `POST /api/survey` - Receives form submissions
  - `GET /survey` - Serves survey page (index.html)

- **Questions source** (`questions.txt`): Single source of truth
  - Plain text format: `id: prompt` and `id_help: help text`
  - Backend reads and parses at runtime
  - Edit this to change survey questions (no rebuild needed)

## Project Structure

```
.
├── backend/                    # Wisp server, REST API
│   ├── src/
│   │   ├── survey/            # Request handlers
│   │   ├── api/
│   │   │   └── questions.gleam # GET /api/questions endpoint
│   │   └── questions_parser.gleam
│   ├── priv/static/           # Frontend files (copied from frontend/build)
│   └── gleam.toml
├── frontend/                   # Lustre interactive app
│   ├── src/pages/
│   │   └── survey.gleam       # Survey component (fetches questions at runtime)
│   ├── index.html             # HTML shell
│   ├── build/                 # Compiled JavaScript (copy to backend/priv/static)
│   └── gleam.toml
├── questions.txt              # Survey questions (source of truth)
└── scripts/
    └── build_frontend.ps1     # Build frontend and copy to backend
```

## Development

```bash
# Build frontend
cd frontend && gleam build

# Copy to backend static
cp -r frontend/build/* backend/priv/static/

# Build backend
cd backend && gleam build

# Run backend
cd backend && gleam run

# Run frontend tests
cd frontend && gleam test

# Run backend tests
cd backend && gleam test
```

## Workflow

1. **Edit `questions.txt`** - Add/modify survey questions
2. **Build frontend** - `cd frontend && gleam build`
3. **Copy to backend** - `cp -r frontend/build/* backend/priv/static/`
4. **Run backend** - `cd backend && gleam run`
5. **Open browser** - `http://localhost:8000/survey`

Changes to `questions.txt` take effect on next page refresh (no rebuild needed).

## Graceful shutdown (dev)

When the backend starts it prints a one-time **Quit URL**. Open it in a browser to stop the server gracefully.

See [ARCHITECTURE.md](./ARCHITECTURE.md) for comprehensive technical documentation.
