# Architecture: Full-Stack Gleam with Lustre + Wisp

## Overview

This is a full-stack Gleam application:

- **Frontend**: Lustre (React-like interactive components) compiled to JavaScript
- **Backend**: Wisp (lightweight HTTP server) with REST API
- **Questions source**: `questions.txt` (single source of truth)

## Data Flow

```
┌─────────────────────┐
│   Browser           │
│  (Lustre App)       │
└──────────┬──────────┘
           │
           │ GET /api/questions (fetch questions JSON)
           ↓
┌─────────────────────────────────────┐
│   Backend (Wisp Server)             │
│  ┌──────────────────────────────┐   │
│  │ GET /api/questions           │   │
│  │ ├─ Read questions.txt        │   │
│  │ ├─ Parse with parser         │   │
│  │ └─ Return JSON array         │   │
│  ├──────────────────────────────┤   │
│  │ POST /api/survey             │   │
│  │ ├─ Receive form submission   │   │
│  │ └─ Log/store response        │   │
│  ├──────────────────────────────┤   │
│  │ GET /survey, /assets, etc.   │   │
│  │ └─ Serve static files        │   │
│  └──────────────────────────────┘   │
└──────────────────┬──────────────────┘
                   │
                   ↓
          ┌────────────────┐
          │  questions.txt │
          │ (source truth) │
          └────────────────┘
```

## Frontend (Lustre)

### Technology
- **Lustre**: Interactive component framework (like React)
- **Target**: JavaScript
- **Build**: `gleam build` outputs to `frontend/build/`

### How It Works
1. User visits `/survey`
2. Backend serves `index.html` from `priv/static`
3. Lustre app initializes and makes `GET /api/questions`
4. Backend returns questions as JSON
5. Lustre renders form dynamically with `list.map` over questions
6. User fills form and submits
7. `POST /api/survey` sends answers

### Key Files
- `frontend/src/pages/survey.gleam` - Survey component
  - `init(_flags)` - Initialize, fetch questions
  - `update(model, msg)` - Handle user interactions
  - `view(model)` - Render form with fetched questions
- `frontend/index.html` - HTML shell with `#app` div for Lustre mount

## Backend (Wisp)

### Technology
- **Wisp**: Lightweight Erlang/BEAM HTTP server
- **Target**: Erlang/BEAM (JVM-like runtime)
- **Port**: 3000 (or configured via env)

### How It Works
1. `gleam run` starts Wisp server
2. Routes requests to handlers
3. `/api/questions` reads `questions.txt` and returns JSON
4. `/api/survey` receives form submissions
5. `/` and static paths served from `backend/priv/static/`

### Key Files
- `backend/src/survey/router.gleam` - Route dispatcher
- `backend/src/api/questions.gleam` - GET /api/questions endpoint
- `backend/src/survey/handlers.gleam` - Request handlers
- `backend/src/questions_parser.gleam` - Parse questions.txt format
- `backend/priv/static/` - Static files (frontend output + dependencies)

## Questions Format

File: `questions.txt`

```
q1: Do you feel prepared for class?
q1_help: Rate your level of preparation (1 = Not prepared, 5 = Well prepared)

q2: Are you engaging with the material?
q2_help: Rate your engagement level (1 = Not engaged, 5 = Very engaged)
```

Parser (`backend/src/questions_parser.gleam`):
- Reads lines in pairs: `id: prompt` + `id_help: help_text`
- Returns `List(Question)` where `Question = { id, prompt, help_text }`
- Backend converts to JSON in `/api/questions` endpoint

## Build & Deploy

### Development Build
```bash
# Build frontend
cd frontend && gleam build

# Copy to backend
cp -r frontend/build/* backend/priv/static/

# Build backend
cd backend && gleam build

# Run backend
gleam run
```

### What Happens
1. Frontend build outputs JavaScript to `frontend/build/`
2. Copy files to `backend/priv/static/` (where Wisp serves from)
3. Backend build compiles Gleam to BEAM bytecode
4. `gleam run` starts the server

### Single Source of Truth: questions.txt
- Edit `questions.txt`
- Changes appear on next page refresh
- No rebuild needed (backend reads at runtime)

## Extensibility

Same pattern works for all features:

### Survey (current)
```
GET /api/questions → questions from questions.txt
POST /api/survey → submit answers
```

### Attendance Tracker
```
GET /api/attendance → fetch attendance data
POST /api/attendance → update attendance
DELETE /api/attendance/{id} → remove entry
```

### Grades
```
GET /api/grades → fetch grade info
POST /api/grades → submit grades
```

### Data Visualization
```
GET /api/stats → fetch aggregated stats
```

### Mood Analysis
```
POST /api/analyze-mood → send mood text to Claude API
```

All use the same pattern:
1. Frontend makes HTTP request
2. Backend fetches/processes data
3. Backend returns JSON
4. Frontend renders with Lustre

## Type Safety

Full end-to-end type safety:

1. **questions_parser.gleam** defines `Question` type
2. Backend API uses `Question` to build JSON
3. Frontend knows exactly what shape to expect
4. Gleam compiler catches all type errors at compile time

Example flow:
```gleam
// Backend: questions_parser.gleam
pub type Question {
  Question(id: String, prompt: String, help_text: String)
}

// Backend: api/questions.gleam
json.array(questions, fn(q: questions_parser.Question) {
  json.object([
    #("id", json.string(q.id)),
    #("prompt", json.string(q.prompt)),
    #("help_text", json.string(q.help_text)),
  ])
})

// Frontend: survey.gleam (expects this exact shape)
pub type Question {
  Question(id: String, prompt: String, help_text: String)
}
```

## Performance

- **Frontend**: Lustre compiles to small JavaScript bundle
- **Backend**: Erlang/BEAM is highly concurrent (handles 1000s of connections)
- **Questions**: Read from file at runtime (no caching needed for small datasets)
- **Rendering**: Questions rendered dynamically with `list.map` (efficient)

## Next Steps

1. Add database for persistent storage (SQLite or PostgreSQL)
2. Add Claude API integration for mood analysis
3. Add more interactive features (attendance tracker, grade calculator)
4. Deploy backend to cloud (AWS, Fly.io, Heroku)
5. Add authentication (JWT tokens)
