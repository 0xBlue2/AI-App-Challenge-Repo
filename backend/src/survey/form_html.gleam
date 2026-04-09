import gleam/list
import gleam/string

import survey/questions.{type Question}

pub fn survey_page() -> String {
  let questions_html =
    questions.all()
    |> list.map(render_question)
    |> string.join("\n")

  "<!doctype html>
<html lang=\"en\">
  <head>
    <meta charset=\"utf-8\" />
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\" />
    <title>Student Readiness Inventory</title>
    <style>
      :root { color-scheme: light; }
      body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Arial, sans-serif; margin: 0; background: #f6f7fb; color: #111827; }
      .container { max-width: 900px; margin: 0 auto; padding: 32px 16px; }
      .card { background: white; border: 1px solid #e5e7eb; border-radius: 12px; padding: 20px; box-shadow: 0 8px 24px rgba(17,24,39,0.06); }
      h1 { font-size: 24px; margin: 0 0 8px; }
      p { margin: 0 0 16px; color: #374151; }
      fieldset { border: 1px solid #e5e7eb; border-radius: 10px; padding: 14px; margin: 16px 0; }
      legend { padding: 0 8px; font-weight: 600; }
      label { display: block; font-weight: 600; margin: 12px 0 6px; }
      input[type=\"text\"], input[type=\"email\"], select, textarea {
        width: 100%; box-sizing: border-box; padding: 10px 12px; border-radius: 10px;
        border: 1px solid #d1d5db; background: #fff;
      }
      textarea { min-height: 90px; }
      .help { font-size: 13px; color: #6b7280; margin-top: 4px; }
      .likert { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 8px; margin-top: 10px; }
      .likert label { font-weight: 500; margin: 0; padding: 10px; border: 1px solid #e5e7eb; border-radius: 10px; text-align: center; cursor: pointer; user-select: none; }
      .likert input { margin-right: 6px; }
      .actions { display: flex; gap: 10px; margin-top: 18px; }
      button { appearance: none; border: 0; border-radius: 10px; padding: 10px 14px; font-weight: 700; cursor: pointer; }
      .primary { background: #2563eb; color: white; }
      .secondary { background: #e5e7eb; color: #111827; }
      .footer { margin-top: 14px; font-size: 13px; color: #6b7280; }
    </style>
  </head>
  <body>
    <div class=\"container\">
      <div class=\"card\">
        <h1>Student Readiness Inventory</h1>
        <p>Please complete the survey below. Your answers help us understand student needs and improve support.</p>

        <form method=\"POST\" action=\"/api/survey\">
          <fieldset>
            <legend>Student info</legend>

            <label for=\"student_name\">Name</label>
            <input id=\"student_name\" name=\"student_name\" type=\"text\" autocomplete=\"name\" required />

            <label for=\"student_email\">Email</label>
            <input id=\"student_email\" name=\"student_email\" type=\"email\" autocomplete=\"email\" required />

            <label for=\"student_grade\">Grade / Year</label>
            <select id=\"student_grade\" name=\"student_grade\" required>
              <option value=\"\">Select…</option>
              <option>9</option>
              <option>10</option>
              <option>11</option>
              <option>12</option>
              <option>College / Adult learner</option>
            </select>
          </fieldset>

          <fieldset>
            <legend>Readiness questions</legend>
            " <> questions_html <> "
          </fieldset>

          <fieldset>
            <legend>Notes (optional)</legend>
            <label for=\"notes\">Anything else you'd like us to know?</label>
            <textarea id=\"notes\" name=\"notes\" placeholder=\"Optional…\"></textarea>
          </fieldset>

          <div class=\"actions\">
            <button class=\"primary\" type=\"submit\">Submit survey</button>
            <button class=\"secondary\" type=\"reset\">Reset</button>
          </div>

          <div class=\"footer\">
            This is a prototype. Submissions are currently logged on the server.
          </div>
        </form>
      </div>
    </div>
  </body>
</html>"
}

pub fn thanks_page() -> String {
  "<!doctype html>
<html lang=\"en\">
  <head>
    <meta charset=\"utf-8\" />
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\" />
    <title>Thanks</title>
    <style>
      body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Arial, sans-serif; margin: 0; background: #f6f7fb; color: #111827; }
      .container { max-width: 700px; margin: 0 auto; padding: 40px 16px; }
      .card { background: white; border: 1px solid #e5e7eb; border-radius: 12px; padding: 20px; box-shadow: 0 8px 24px rgba(17,24,39,0.06); }
      a { color: #2563eb; text-decoration: none; font-weight: 700; }
    </style>
  </head>
  <body>
    <div class=\"container\">
      <div class=\"card\">
        <h1>Thank you!</h1>
        <p>Your survey has been submitted.</p>
        <p><a href=\"/survey\">Submit another response</a></p>
      </div>
    </div>
  </body>
</html>"
}

fn render_question(q: Question) -> String {
  // Each question is rendered as a Likert 1-5 group.
  // The `name` is the question id, so the POST body is easy to decode.
  let prompt = q.prompt
  let help = q.help_text
  let id = q.id

  "<div class=\"question\">
  <label>" <> escape_html(prompt) <> "</label>
  <div class=\"help\">" <> escape_html(help) <> "</div>
  <div class=\"likert\">
    " <> render_choice(id, "1", "1") <> "\n" <> render_choice(id, "2", "2") <> "\n" <> render_choice(
    id,
    "3",
    "3",
  ) <> "\n" <> render_choice(id, "4", "4") <> "\n" <> render_choice(
    id,
    "5",
    "5",
  ) <> "
  </div>
</div>"
}

fn render_choice(name: String, value: String, label: String) -> String {
  "<label><input type=\"radio\" name=\""
  <> escape_attr(name)
  <> "\" value=\""
  <> escape_attr(value)
  <> "\" required />"
  <> escape_html(label)
  <> "</label>"
}

fn escape_html(input: String) -> String {
  input
  |> string.replace("&", "&amp;")
  |> string.replace("<", "&lt;")
  |> string.replace(">", "&gt;")
  |> string.replace("\"", "&quot;")
  |> string.replace("'", "&#39;")
}

fn escape_attr(input: String) -> String {
  // Same escaping rules for this simple use case.
  escape_html(input)
}
