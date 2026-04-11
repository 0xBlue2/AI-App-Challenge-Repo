# Simplified Architecture: Runtime Questions Fetching

## The Idea

Instead of generating code at build-time, the Lustre survey fetches questions from the backend at runtime.

**Benefits:**
- ✓ No build-time code generation
- ✓ Questions change immediately without rebuild
- ✓ Single Lustre file handles all question rendering
- ✓ Simpler architecture
- ✓ Easier to debug

## How It Works

```
START: User visits /survey
    ↓
Backend serves index.html + Lustre app JavaScript
    ↓
Lustre app initializes
    ↓
Calls: GET /api/questions
    ↓
Backend reads questions.txt, returns JSON:
    [
      { id: "q1_confidence", prompt: "...", help_text: "..." },
      { id: "q2_time_management", prompt: "...", help_text: "..." },
      ...
    ]
    ↓
Lustre receives questions
    ↓
Renders form using list.map(questions, render_question)
    ↓
User fills form and submits
    ↓
POST /api/survey with answers
```

## File Structure

```
backend/
├── src/
│   ├── api/
│   │   ├── questions.gleam     # NEW: Serves questions as JSON
│   │   └── handlers.gleam      # Survey submission
│   └── survey/
│       ├── router.gleam        # Updated: Add GET /api/questions
│       └── handlers.gleam      # Serve index.html

frontend/
├── src/
│   ├── pages/
│   │   ├── survey.gleam        # NEW: Fetches questions at runtime
│   │   └── attendance.gleam    # Other features
│   ├── shared/types.gleam
│   └── api/client.gleam
└── index.html                  # HTML shell
```

## Key Files

### Backend: `backend/src/api/questions.gleam`

```gleam
pub fn get_questions(_req: wisp.Request) -> wisp.Response {
  case simplifile.read("../questions.txt") {
    Ok(content) ->
      case questions_parser.parse(content) {
        Ok(questions) ->
          // Convert to JSON and return
          json_response(questions)
        Error(_) ->
          error_response("Parse error")
      }
    Error(_) ->
      error_response("File not found")
  }
}
```

**Flow:**
1. Request arrives: `GET /api/questions`
2. Read `questions.txt` from disk
3. Parse with `questions_parser.parse()`
4. Convert to JSON array
5. Return with `application/json` content-type

### Frontend: `frontend/src/pages/survey.gleam`

```gleam
pub type Model {
  Model(
    questions: List(Question),    // Fetched from backend
    loading: Bool,
    student_name: String,
    student_email: String,
    student_grade: String,
    answers: dict.Dict(String, Int),
    notes: String,
    submitted: Bool,
    error: String,
  )
}

fn init(model: Model) -> #(Model, effect.Effect(Msg)) {
  // Fetch questions when app starts
  #(model, fetch_questions())
}
```

**Flow:**
1. Lustre app initializes
2. Calls `fetch_questions()` (effect)
3. Makes HTTP GET to `/api/questions`
4. Receives JSON with questions
5. Parses JSON into `List(Question)`
6. Sends `QuestionsLoaded(Ok(questions))` message
7. Update handler stores questions in model
8. View re-renders with questions
9. User sees form with all questions

### Rendering

```gleam
fn view_form(model: Model) -> element.Element(Msg) {
  html.fieldset([], [
    html.legend([], [element.text("Readiness questions")]),
    // Map over questions and render each one
    ..list.map(model.questions, render_question(model, _)),
  ])
}

fn render_question(
  model: Model,
  question: Question,
) -> element.Element(Msg) {
  html.div([attribute.class("question")], [
    html.label([], [element.text(question.prompt)]),
    html.div([attribute.class("help")], [element.text(question.help_text)]),
    html.div([attribute.class("likert")], [
      ..list.range(1, 6) |> list.map(fn(value) {
        // Render 1-5 radio buttons
      })
    ]),
  ])
}
```

## Development Workflow

### Step 1: Start Backend

```bash
cd backend
gleam run
# Listens on http://localhost:8000
# Serves GET /api/questions endpoint
```

### Step 2: Start Frontend (dev mode)

```bash
cd frontend
gleam build
# Compiles to JavaScript
```

### Step 3: Open in Browser

```
http://localhost:8000/survey
```

Browser will:
1. Request `index.html` from backend
2. Load Lustre app JavaScript
3. App starts and calls `GET /api/questions`
4. Form loads with questions

### Step 4: Edit Questions

Edit `questions.txt`:
```
q1_new_id
New question?
Help text here
likert_5
---
```

**No rebuild needed!** Just refresh browser. Backend will serve updated questions.

## Advantages Over Code Generation

| Aspect | Code Generation | Runtime Fetching |
|--------|-----------------|------------------|
| **Build Time** | Slower (regenerate code) | Faster (just compile JS) |
| **Changes** | Requires rebuild | Instant (refresh browser) |
| **Complexity** | Extra build step | Simpler architecture |
| **Error Handling** | Build-time errors | Runtime errors (caught by Lustre) |
| **Flexibility** | Static at compile-time | Can change dynamically |

**For your use case:** Runtime fetching is simpler and better!

## Testing the Survey

```bash
# 1. Ensure backend is running
cd backend && gleam run

# 2. In another terminal, compile frontend
cd frontend && gleam build

# 3. Visit http://localhost:8000/survey

# 4. Try:
#    - Form loads with questions from backend
#    - Click +/- to select answers
#    - Fill in name, email, grade
#    - Click Submit
#    - Check backend terminal for submission log

# 5. Edit questions.txt and refresh browser
#    - Questions update without rebuilding!
```

## Next: Wire Up HTTP Client

The current survey.gleam has `fetch_questions()` that returns `effect.none()`.

You need to wire up the actual HTTP call:

```gleam
import lustre_http

fn fetch_questions() -> effect.Effect(Msg) {
  lustre_http.get(
    "/api/questions",
    fn(response) {
      // Parse response into List(Question)
      // Send QuestionsLoaded message
      QuestionsLoaded(Ok(questions))
    }
  )
}
```

This will be straightforward with `lustre_http`.

## Database Persistence (Later)

When you're ready to save survey responses:

```gleam
// In backend handler
pub fn post_survey(req: wisp.Request) -> wisp.Response {
  use form <- wisp.require_form(req)
  
  // Parse form
  case schema.decode(form.values) {
    Ok(submission) -> {
      // Save to database
      db.insert_submission(submission)
      
      // Return success
      wisp.response(200)
      |> wisp.set_body(wisp.Text("{\"status\": \"ok\"}"))
    }
    Error(_) ->
      wisp.response(400)
      |> wisp.set_body(wisp.Text("{\"error\": \"Invalid form\"}"))
  }
}
```

## This Architecture Scales

The same pattern works for all your features:

```gleam
// Attendance Tracker
GET /api/attendance → List of classes
POST /api/attendance → Save attendance

// Grades
GET /api/grades → List of grades
POST /api/grades → Save grade

// Mood Analyzer
POST /api/analyze-mood → Send text to Claude, get sentiment
GET /api/mood-history → Get past moods

// Deadlines
GET /api/deadlines → List of all deadlines

// Data Viz
GET /api/stats → Aggregated data for charts
```

All follow same pattern:
1. Frontend makes HTTP request to backend API
2. Backend reads data / calls external service / queries database
3. Backend returns JSON
4. Frontend receives JSON in Lustre
5. Lustre renders UI
6. User interacts with UI
7. Lustre sends updates back to backend if needed

## Summary

- ✓ Removed build.gleam (no code generation needed)
- ✓ Backend serves questions as JSON via `/api/questions`
- ✓ Frontend fetches questions at runtime
- ✓ Lustre renders form dynamically
- ✓ Questions change without rebuild
- ✓ Simpler, cleaner architecture
- ✓ Same pattern scales to all features

This is the right approach!
