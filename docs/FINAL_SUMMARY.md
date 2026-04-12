# Final Architecture: Simplified & Clean

## The Journey

1. **Original**: Static HTML generation at build-time (over-engineered)
2. **POC v1**: Generate Lustre code at build-time from questions.txt (better, but complex)
3. **Final**: Fetch questions at runtime from backend API (simplest & best!)

## Final Architecture

```
┌──────────────────────────────────────┐
│  Browser (Lustre App)                │
│  ┌────────────────────────────────┐  │
│  │ Survey Component               │  │
│  │ - Fetches /api/questions       │  │
│  │ - Renders questions list       │  │
│  │ - Handles form submission      │  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘
        ↓ GET /api/questions
        ↓ POST /api/survey
        ↓ GET /api/attendance
        ↑ (JSON responses)
        
┌──────────────────────────────────────┐
│  Backend (Wisp API Server)           │
│  ┌────────────────────────────────┐  │
│  │ GET /api/questions             │  │
│  │ ├─ Read questions.txt          │  │
│  │ ├─ Parse with questions_parser │  │
│  │ └─ Return JSON                 │  │
│  ├────────────────────────────────┤  │
│  │ POST /api/survey               │  │
│  │ ├─ Validate submission         │  │
│  │ ├─ Log/store in database       │  │
│  │ └─ Return response             │  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘
        ↓ File I/O
        ↓ Database queries
        ↓ External APIs (Claude, etc.)
        
┌──────────────────────────────────────┐
│  Resources                           │
│  ├─ questions.txt (single source)    │
│  ├─ SQLite database (optional)       │
│  └─ External APIs (Claude, etc.)     │
└──────────────────────────────────────┘
```

## Key Principle

**Separation of Concerns:**
- **Backend**: Data source (read/write)
- **Frontend**: User interface (render/interact)
- **Queries.txt**: Single source of truth

## What You Get

✓ **No build-time code generation** → Simpler toolchain
✓ **Questions from backend API** → Flexible, can change anytime
✓ **Lustre handles rendering** → Type-safe, interactive
✓ **Same pattern for all features** → Consistent architecture
✓ **End-to-end Gleam** → Type safety everywhere

## How Each Feature Works

### Survey
```
User visits /survey
↓
Lustre app fetches GET /api/questions
↓
Backend reads questions.txt, returns JSON
↓
Lustre renders form from questions
↓
User submits form
↓
POST /api/survey with answers
↓
Backend validates and logs
```

### Attendance Tracker
```
User navigates to /attendance
↓
Lustre app fetches GET /api/attendance
↓
Backend returns list of classes with attendance data
↓
Lustre renders interactive attendance tracker
↓
User clicks +/- to update attendance
↓
Lustre state updates immediately (optimistic)
↓
User clicks Save → POST /api/attendance
↓
Backend persists to database
```

### Grade Calculator
```
User navigates to /grades
↓
Lustre app renders calculator form
↓
User enters grades + weights
↓
Lustre calculates GPA in real-time
↓
User clicks Save → POST /api/grades
↓
Backend persists to database
↓
User can later view GET /api/grades to reload
```

### Mood Analyzer
```
User navigates to /mood
↓
Lustre app renders text input
↓
User types feeling
↓
User clicks Analyze → POST /api/analyze-mood
↓
Backend calls Claude API
↓
Backend returns sentiment + confidence
↓
Lustre displays result
↓
User can save → POST /api/save-mood
```

## Files Created

### Backend
- `backend/src/api/questions.gleam` - Serve questions as JSON
- `backend/src/survey/router.gleam` - Updated to add /api/questions route

### Frontend
- `frontend/src/pages/survey.gleam` - Fetch & render questions at runtime
- `frontend/src/pages/attendance.gleam` - Interactive attendance tracker example
- `frontend/index.html` - HTML shell
- `frontend/gleam.toml` - Dependencies

### Documentation
- `RUNTIME_QUESTIONS.md` - How the new approach works
- `FRAMEWORK_RECOMMENDATIONS.md` - Tech stack choices
- This file - Final summary

## Running It

```bash
# Terminal 1: Backend
cd backend
gleam run
# Serves:
#   - GET /api/questions → questions from questions.txt
#   - POST /api/survey → handle submissions
#   - GET /survey → serves index.html

# Terminal 2: Frontend (when ready)
cd frontend
gleam build
# Outputs JavaScript that loads in browser

# Browser: http://localhost:8000/survey
# Lustre app loads, fetches questions, renders form
```

## Edit Questions

Just edit `questions.txt` and refresh browser.

No build needed! Backend automatically serves updated questions.

## Removed

- `frontend/src/build.gleam` - No longer needed
- Build-time code generation complexity

## Added

- `backend/src/api/questions.gleam` - Questions API endpoint
- `RUNTIME_QUESTIONS.md` - Documentation for new approach

## Why This Is Better

| Aspect | Build-Time Generation | Runtime Fetching |
|--------|---|---|
| Simplicity | Complex | Simple |
| Build time | Longer | Shorter |
| Question changes | Rebuild required | Instant |
| Error handling | Build-time | Runtime (Lustre handles) |
| Flexibility | Static | Dynamic |
| Scalability | Doesn't scale | Scales to all features |

## Next Steps

1. Wire up HTTP client in survey.gleam to actually call /api/questions
2. Test the survey loads with questions from backend
3. Add other features (attendance, grades, etc.) using same pattern
4. Add database when ready for persistence
5. Add Claude integration for mood analyzer

---

**This is your final architecture!**

Simple, clean, and scales to everything you want to build.

All in Gleam. All type-safe. All elegant.
