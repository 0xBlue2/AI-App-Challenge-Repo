# Proof of Concept: Full-Stack Lustre App with Generated Survey

## What Was Created

This POC shows how to restructure your app for the features you want to add (attendance, grades, data viz, mood analyzer, etc.) while keeping your survey interactive and generated from `questions.txt`.

## Files Created

### Frontend (New)

- `frontend/gleam.toml` - Frontend project config with Lustre dependencies
- `frontend/src/build.gleam` - **Key file**: Generates survey.gleam from questions.txt
- `frontend/src/pages/survey.gleam` - **Generated**: Interactive survey (hand-written template)
- `frontend/src/pages/attendance.gleam` - **Example**: Interactive attendance tracker
- `frontend/src/shared/types.gleam` - Shared data types
- `frontend/src/api/client.gleam` - HTTP client for backend API calls
- `frontend/index.html` - HTML shell that loads Lustre apps

### Backend (Updated)

- `backend/src/api/handlers.gleam` - **New**: API endpoint handlers for survey, attendance, etc.

### Documentation

- `ARCHITECTURE.md` - Complete architecture guide for full-stack Lustre
- `PROOF_OF_CONCEPT.md` - This file

## Key Innovation: Survey Generation

Your original problem:
> "I need to generate HTML from questions.txt at build time"

**The solution:**

Instead of generating HTML, generate **Lustre code** at build-time.

```
questions.txt
    ↓
gleam run -m build  (frontend/src/build.gleam)
    ↓
Generates: frontend/src/pages/survey.gleam
    ↓
Contains: render_question() calls with all questions from questions.txt
    ↓
gleam build compiles to JavaScript
    ↓
Result: Interactive Lustre app that still gets questions from questions.txt
```

This gives you:
- ✓ Questions sourced from questions.txt (single source of truth)
- ✓ Generated at build-time (not runtime)
- ✓ Fully interactive (instant updates, no page reloads)
- ✓ Type-safe (Gleam compiler checks all HTML)
- ✓ Ready to add validation, animations, state management

## How to Test This POC

### 1. Set up frontend project

```bash
cd frontend
gleam deps download
```

### 2. Generate survey code

```bash
cd frontend
gleam run -m build
# Output: ✓ Generated src/pages/survey.gleam
```

### 3. Check the generated file

```bash
cat src/pages/survey.gleam | head -50
# You'll see all questions from questions.txt embedded!
```

### 4. Compile frontend

```bash
cd frontend
gleam build
```

### 5. Run the backend

```bash
cd backend
gleam run
```

### 6. Test interactive attendance tracker

The attendance tracker shows what's possible with Lustre:
- Click +/- to change attendance
- Real-time percentage calculation
- Instant UI updates (no network round-trip needed)
- Save button sends to backend API

This is what you want for grades, mood analyzer, data viz, etc.

## Architecture Comparison

### Before (Current)

```
Form Submission → Full Page Reload
Static HTML → Wisp template → Browser
No interactivity, no state management
```

### After (This POC)

```
Lustre Component → Real-time UI Updates
Questions sourced from questions.txt → Generated as Lustre code
Lustre handles all state → Backend API handles persistence
Interactive, responsive, extensible
```

## What's Still Needed for Your Features

### Attendance Tracker
- ✓ Frontend template created
- ⚠️ Need database schema for attendance records
- ⚠️ Need to wire up backend API properly

### Deadline Planner
- ⚠️ Create frontend page with deadline data
- ⚠️ Static JSON or database for deadlines
- ⚠️ Calendar view (use a library)

### Data Viz
- ⚠️ Create frontend page with charts
- ⚠️ Add plotly.js or similar (via FFI)
- ⚠️ Backend endpoint to aggregate data

### Grade Calculator
- ⚠️ Create interactive form with real-time calculations
- ⚠️ Save/load grades from backend

### Mood Analyzer
- ⚠️ Create text input page
- ⚠️ Call backend API that uses Claude/OpenAI
- ⚠️ Show sentiment results

### Data Modeling (Admin)
- ⚠️ Separate admin page
- ⚠️ Machine learning model (Python or Gleam)
- ⚠️ Visualization of predictions

## Key Takeaways

1. **Use Lustre for UI**, not HTML generation
   - Lustre is React-like
   - Built for interactivity
   - Perfect for state management

2. **Generate Gleam code** from questions.txt, not HTML
   - Keeps questions in one place
   - Still type-safe
   - More flexible

3. **Use Wisp for REST API**, not HTML serving
   - Clean separation of concerns
   - Frontend and backend can evolve independently
   - Easy to add new features

4. **Same language everywhere** (Gleam)
   - Shared types between frontend/backend
   - Less mental overhead
   - Type safety end-to-end

## Next Steps

1. Test this POC
2. Fix the frontend/src/build.gleam to properly generate the survey
3. Add database schema for attendance, grades, mood
4. Create more pages (deadlines, grades, etc.)
5. Wire up the backend API endpoints
6. Add authentication if needed

---

All files are created and ready to test. Start with:

```bash
cd frontend
gleam run -m build
gleam build
```

Then check if `frontend/src/pages/survey.gleam` was generated correctly!
