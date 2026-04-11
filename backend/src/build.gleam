import gleam/io
import gleam/list
import gleam/string
import lustre/attribute
import lustre/element
import lustre/element/html
import simplifile

import questions_parser

pub fn main() {
  io.println("Building static survey HTML...")

  // Read questions from file (script runs from backend dir)
  case simplifile.read("../questions.txt") {
    Ok(content) -> {
      case questions_parser.parse(content) {
        Ok(questions) -> {
          // Generate survey form HTML
          let survey_html = render_survey_form(questions)
          case simplifile.write("./priv/static/survey.html", survey_html) {
            Ok(Nil) -> {
              io.println("✓ Generated priv/static/survey.html")
            }
            Error(e) -> {
              io.println("✗ Failed to write survey.html: " <> string.inspect(e))
            }
          }

          // Generate thanks page
          let thanks_html = render_thanks_page()
          case simplifile.write("./priv/static/thanks.html", thanks_html) {
            Ok(Nil) -> {
              io.println("✓ Generated priv/static/thanks.html")
            }
            Error(e) -> {
              io.println("✗ Failed to write thanks.html: " <> string.inspect(e))
            }
          }
        }
        Error(err) -> {
          io.println("✗ Failed to parse questions.txt: " <> string.inspect(err))
        }
      }
    }
    Error(e) -> {
      io.println("✗ Failed to read questions.txt: " <> string.inspect(e))
    }
  }
}

fn render_survey_form(questions: List(questions_parser.Question)) -> String {
  let questions_elements =
    questions
    |> list.map(render_question_element)

  html.html([], [
    html.head([], [
      html.meta([attribute.charset("utf-8")]),
      html.meta([
        attribute.name("viewport"),
        attribute.content("width=device-width, initial-scale=1"),
      ]),
      html.title([], "Student Readiness Inventory"),
      html.style([], style_css()),
    ]),
    html.body([], [
      html.div([attribute.class("container")], [
        html.div([attribute.class("card")], [
          html.h1([], [element.text("Student Readiness Inventory")]),
          html.p([], [
            element.text(
              "Please complete the survey below. Your answers help us understand student needs and improve support.",
            ),
          ]),
          html.form(
            [
              attribute.method("POST"),
              attribute.action("/api/survey"),
            ],
            [
              html.fieldset([], [
                html.legend([], [element.text("Student info")]),
                html.label([attribute.for("student_name")], [
                  element.text("Name"),
                ]),
                html.input([
                  attribute.id("student_name"),
                  attribute.name("student_name"),
                  attribute.type_("text"),
                  attribute.autocomplete("name"),
                  attribute.required(True),
                ]),
                html.label([attribute.for("student_email")], [
                  element.text("Email"),
                ]),
                html.input([
                  attribute.id("student_email"),
                  attribute.name("student_email"),
                  attribute.type_("email"),
                  attribute.autocomplete("email"),
                  attribute.required(True),
                ]),
                html.label([attribute.for("student_grade")], [
                  element.text("Grade / Year"),
                ]),
                html.select(
                  [
                    attribute.id("student_grade"),
                    attribute.name("student_grade"),
                    attribute.required(True),
                  ],
                  [
                    html.option([], "Select…"),
                    html.option([], "9"),
                    html.option([], "10"),
                    html.option([], "11"),
                    html.option([], "12"),
                    html.option([], "College / Adult learner"),
                  ],
                ),
              ]),
              html.fieldset([], [
                html.legend([], [element.text("Readiness questions")]),
                ..questions_elements
              ]),
              html.fieldset([], [
                html.legend([], [element.text("Notes (optional)")]),
                html.label([attribute.for("notes")], [
                  element.text("Anything else you'd like us to know?"),
                ]),
                html.textarea(
                  [
                    attribute.id("notes"),
                    attribute.name("notes"),
                    attribute.placeholder("Optional…"),
                  ],
                  "",
                ),
              ]),
              html.div([attribute.class("actions")], [
                html.button(
                  [attribute.class("primary"), attribute.type_("submit")],
                  [element.text("Submit survey")],
                ),
                html.button(
                  [attribute.class("secondary"), attribute.type_("reset")],
                  [element.text("Reset")],
                ),
              ]),
              html.div([attribute.class("footer")], [
                element.text(
                  "This is a prototype. Submissions are currently logged on the server.",
                ),
              ]),
            ],
          ),
        ]),
      ]),
    ]),
  ])
  |> element.to_document_string()
}

fn render_thanks_page() -> String {
  html.html([], [
    html.head([], [
      html.meta([attribute.charset("utf-8")]),
      html.meta([
        attribute.name("viewport"),
        attribute.content("width=device-width, initial-scale=1"),
      ]),
      html.title([], "Thanks"),
      html.style([], thanks_style_css()),
    ]),
    html.body([], [
      html.div([attribute.class("container")], [
        html.div([attribute.class("card")], [
          html.h1([], [element.text("Thank you!")]),
          html.p([], [element.text("Your survey has been submitted.")]),
          html.p([], [
            html.a([attribute.href("/survey")], [
              element.text("Submit another response"),
            ]),
          ]),
        ]),
      ]),
    ]),
  ])
  |> element.to_document_string()
}

fn render_question_element(q: questions_parser.Question) -> element.Element(Nil) {
  html.div([], [
    html.label([], [element.text(q.prompt)]),
    html.div([attribute.class("help")], [element.text(q.help_text)]),
    html.div([attribute.class("likert")], [
      render_choice_element(q.id, "1"),
      render_choice_element(q.id, "2"),
      render_choice_element(q.id, "3"),
      render_choice_element(q.id, "4"),
      render_choice_element(q.id, "5"),
    ]),
  ])
}

fn render_choice_element(name: String, value: String) -> element.Element(Nil) {
  html.label([], [
    html.input([
      attribute.type_("radio"),
      attribute.name(name),
      attribute.value(value),
      attribute.required(True),
    ]),
    element.text(value),
  ])
}

fn style_css() -> String {
  ":root { color-scheme: light; }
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
.footer { margin-top: 14px; font-size: 13px; color: #6b7280; }"
}

fn thanks_style_css() -> String {
  "body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Arial, sans-serif; margin: 0; background: #f6f7fb; color: #111827; }
.container { max-width: 700px; margin: 0 auto; padding: 40px 16px; }
.card { background: white; border: 1px solid #e5e7eb; border-radius: 12px; padding: 20px; box-shadow: 0 8px 24px rgba(17,24,39,0.06); }
a { color: #2563eb; text-decoration: none; font-weight: 700; }"
}
