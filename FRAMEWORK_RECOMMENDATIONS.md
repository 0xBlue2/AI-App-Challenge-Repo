# Framework Recommendations by Feature

Your original question:
> "Explain some good framework choices if I end up adding these features..."

Here's what to use for each one:

## Your Features & Recommended Stack

| Feature | Frontend | Backend | Comments |
|---------|----------|---------|----------|
| **Survey** | Lustre (generated) | Wisp API | Generated from questions.txt |
| **Attendance Tracker** | Lustre | Wisp + SQLite | Real-time UI + persistent storage |
| **Deadline Planner** | Lustre | Static JSON | Could be just frontend if data is small |
| **Data Viz** | Lustre + Plotly | Wisp API | Interactive charts with live data |
| **Grade Calculator** | Lustre | Wisp API | Real-time math, optional persistence |
| **Mood Analyzer** | Lustre | Wisp + Claude API | Call external AI service from backend |
| **Data Modeling (Admin)** | Lustre | Python/R + Wisp | Separate backend service for ML |

## Why This Stack

### Frontend: **Lustre**

✓ React-like, built for interactivity  
✓ Real-time state management  
✓ Type-safe (Gleam)  
✓ Small bundle size  
✓ Familiar if you know React  

```gleam
// Example: Grade calculator with live updates
SetGrade(course, score)  // Updates immediately
  → recalculates overall GPA
  → updates chart
  → no network call needed
```

### Backend: **Wisp** (already using)

✓ Lightweight framework  
✓ Good enough for APIs  
✓ Runs on BEAM (reliable)  
✓ Minimal overhead  
✓ Works with Gleam's Result/Option types  

```gleam
// Example: Grade calculator endpoint
POST /api/calculate-gpa
  → decode grades from JSON
  → calculate
  → return result
```

### Database: **SQLite** (initially)

✓ No separate database server  
✓ Good for small/medium data  
✓ Easy to set up  
✓ Fine for a student app  

```
attendance_records
├── student_id
├── class_id
├── date
└── present (bool)

grades
├── student_id
├── course
├── grade
└── weight
```

When you grow → PostgreSQL (same Gleam code, just different connection)

### AI Integration: **Claude API** (mood analyzer)

```gleam
// backend/src/ai/sentiment.gleam
pub fn analyze(text: String) -> Result(SentimentResult, Error) {
  // Call Claude API with student feedback
  // Return sentiment + confidence
  // Cache results if needed
}
```

**Why Claude over OpenAI?**
- Better for understanding context
- Good safety defaults
- Great API documentation
- Generous free tier

### Data Modeling: **Python** (separate service)

```
┌─ Gleam Frontend (Lustre)
├─ Gleam Backend (Wisp)
│  └─ Calls → Python ML Service
│     ├─ Scikit-learn for ML
│     ├─ Pandas for data processing
│     └─ FastAPI for HTTP API
└─ SQLite Database
```

Or use **Gleam + a library** if you want everything in Gleam:
- `glm` - Gleam Linear Model (small, focused)
- Or just compute it directly in Gleam (simple algorithms)

## Honest Comparison: Alternatives Rejected

### Why NOT separate frontend framework (React, Vue, Svelte)?

```
React:
- Need Node.js toolchain
- Different language (TypeScript)
- Larger bundle size
- More opinionated
- But: massive ecosystem

Svelte:
- Smaller bundle
- Good DX
- But: still separate language/ecosystem

Conclusion: Lustre is simpler for your use case since you already know Gleam
```

### Why NOT just use Lustre SSG (static site generator)?

```
Lustre SSG:
- Great for blogs/docs
- Build-time rendering
- But: You need CLIENT-SIDE state for:
  - Attendance tracker (add/remove classes)
  - Grade calculator (input → calculate → display)
  - Mood analyzer (type → analyze → show results)
  
Your app is INTERACTIVE, not static.
Lustre SSG is the wrong tool.
```

### Why NOT Full-Stack Framework (Next.js, SvelteKit, etc.)?

```
Pros:
- Everything in one framework
- Easy deployment
- Great DX

Cons:
- Another language (TypeScript/JavaScript)
- More overhead
- Larger ecosystem to learn
- Can't use Gleam end-to-end

Since you want to use Gleam everywhere, Lustre is better.
```

## The Decision Tree

```
"Do I need interactivity?"
    ↓ YES
  → Lustre (not Lustre SSG)

"Do I need state management?"
    ↓ YES
  → Lustre (it's built for it)

"Do I need a backend?"
    ↓ YES
  → Wisp (you're already using it)

"Do I need a database?"
    ↓ YES
  → SQLite (easy, then PostgreSQL)

"Do I need to call external APIs?"
    ↓ YES
  → Call from Wisp backend (security)

"Do I need machine learning?"
    ↓ YES
  → Python FastAPI (for now, Gleam later)

Result: Lustre + Wisp + SQLite + Claude API + Python ML
```

## Real Examples from Your Features

### Example 1: Attendance Tracker

```
Frontend (Lustre):
  click +  →  IncrementAttendance  →  model.attended = 9  →  UI updates instantly
  
When done:
  click Save  →  POST /api/attendance  →  Backend stores

Backend (Wisp):
  POST /api/attendance
    → parse JSON
    → insert into SQLite
    → return {"status": "ok"}

Database (SQLite):
  attendance(student_id, class_id, attended, total)
```

### Example 2: Mood Analyzer

```
Frontend (Lustre):
  user types feeling  →  AnalyzeMood(text)  →  POST /api/analyze-mood
  
Backend (Wisp):
  POST /api/analyze-mood
    → extract text
    → call Claude API with system prompt
    → parse sentiment
    → return { sentiment: "negative", confidence: 0.92 }
    
Frontend receives:
  → displays emoji + color + message
  → saves to database for later analysis

Database (SQLite):
  mood_records(student_id, date, sentiment, confidence, text)
```

### Example 3: Data Viz

```
Frontend (Lustre):
  render chart with Plotly.js FFI
  
Backend (Wisp):
  GET /api/attendance/stats
    → query SQLite
    → aggregate by week
    → return [{week: 1, attended: 8, total: 12}, ...]
    
Frontend:
  → receives data
  → passes to Plotly
  → chart updates reactively
```

## Technology Cost Analysis

| Tech | Learning | Setup | Maintenance |
|------|----------|-------|-------------|
| Lustre | Medium (if you know React) | 10 min | Low |
| Wisp | Low (already using) | 0 min | Low |
| SQLite | Low | 5 min | Low |
| Claude API | Low | 5 min | Low |
| Python ML | Medium | 30 min | Medium |

**Total setup time: ~50 minutes**

**You already have:**
- ✓ Gleam knowledge
- ✓ Wisp setup
- ✓ Questions.txt format
- ✓ Backend running

**You just need to add:**
- Lustre frontend
- SQLite database
- API endpoints
- Claude integration

## Migration Path (Optional)

If you want to gradually move to this architecture:

**Phase 1 (Now):** Keep current survey, add attendance tracker as Lustre page
**Phase 2:** Add grade calculator, deadline planner
**Phase 3:** Add mood analyzer with Claude integration
**Phase 4:** Add data visualization
**Phase 5:** Add admin panel with data modeling (Python service)

You don't have to do it all at once!

---

## TL;DR

**Use Lustre for everything interactive** (which is all your features).

Don't overthink it. This stack is perfect for your use case:

```
┌────────────────────────────────┐
│   Lustre (Frontend)            │
│   Interactive components       │
│   State management             │
└────────────────────────────────┘
        ↓ API calls ↑
┌────────────────────────────────┐
│   Wisp (Backend)               │
│   REST endpoints               │
│   Business logic               │
└────────────────────────────────┘
        ↓ SQL ↑
┌────────────────────────────────┐
│   SQLite (Database)            │
│   Student records              │
│   Attendance, grades, mood      │
└────────────────────────────────┘
```

All in Gleam. All type-safe. All end-to-end.

This is the right choice for your app.
