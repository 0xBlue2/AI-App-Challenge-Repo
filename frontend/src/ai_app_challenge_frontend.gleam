import lustre
import lustre/attribute
import lustre/element/html

pub fn main() {
  let app = lustre.element(view())
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn view() {
  html.div([attribute.class("container")], [
    html.div([attribute.class("card")], [
      html.h1([], [html.text("Student Readiness Inventory")]),
      html.p([], [
        html.text(
          "Please complete the survey below. Your answers help us understand student needs and improve support.",
        ),
      ]),
      html.form(
        [
          attribute.method("POST"),
          attribute.action("/api/survey"),
        ],
        [
          student_info(),
          readiness_questions(),
          notes(),
          actions(),
          html.div([attribute.class("footer")], [
            html.text("This is a prototype. Submissions are logged on the server."),
          ]),
        ],
      ),
    ]),
  ])
}

fn student_info() {
  html.fieldset([], [
    html.legend([], [html.text("Student info")]),
    html.label([attribute.for("student_name")], [html.text("Name")]),
    html.input([
      attribute.id("student_name"),
      attribute.name("student_name"),
      attribute.type_("text"),
      attribute.autocomplete("name"),
      attribute.required(True),
    ]),
    html.label([attribute.for("student_email")], [html.text("Email")]),
    html.input([
      attribute.id("student_email"),
      attribute.name("student_email"),
      attribute.type_("email"),
      attribute.autocomplete("email"),
      attribute.required(True),
    ]),
    html.label([attribute.for("student_grade")], [html.text("Grade / Year")]),
    html.select(
      [
        attribute.id("student_grade"),
        attribute.name("student_grade"),
        attribute.required(True),
      ],
      [
        html.option([attribute.value("")], "Select…"),
        html.option([], "9"),
        html.option([], "10"),
        html.option([], "11"),
        html.option([], "12"),
        html.option([], "College / Adult learner"),
      ],
    ),
  ])
}

fn readiness_questions() {
  html.fieldset([], [
    html.legend([], [html.text("Readiness questions")]),
    question(
      "q1_confidence",
      "I feel confident about my ability to succeed in my classes.",
      "1 = Strongly disagree, 5 = Strongly agree",
    ),
    question(
      "q2_time_management",
      "I manage my time well and can keep up with deadlines.",
      "1 = Strongly disagree, 5 = Strongly agree",
    ),
    question(
      "q3_study_habits",
      "I have study habits that work well for me.",
      "1 = Strongly disagree, 5 = Strongly agree",
    ),
    question(
      "q4_support",
      "I know where to get help if I am struggling.",
      "1 = Strongly disagree, 5 = Strongly agree",
    ),
    question(
      "q5_goals",
      "I have clear goals for this term.",
      "1 = Strongly disagree, 5 = Strongly agree",
    ),
  ])
}

fn question(id: String, prompt: String, help_text: String) {
  html.div([], [
    html.label([], [html.text(prompt)]),
    html.div([attribute.class("help")], [html.text(help_text)]),
    html.div([attribute.class("likert")], [
      radio(id, "1"),
      radio(id, "2"),
      radio(id, "3"),
      radio(id, "4"),
      radio(id, "5"),
    ]),
  ])
}

fn radio(name: String, value: String) {
  html.label([], [
    html.input([
      attribute.type_("radio"),
      attribute.name(name),
      attribute.value(value),
      attribute.required(True),
    ]),
    html.text(value),
  ])
}

fn notes() {
  html.fieldset([], [
    html.legend([], [html.text("Notes (optional)")]),
    html.label([attribute.for("notes")], [html.text("Anything else you'd like us to know?")]),
    html.textarea(
      [
        attribute.id("notes"),
        attribute.name("notes"),
        attribute.placeholder("Optional…"),
      ],
      "",
    ),
  ])
}

fn actions() {
  html.div([attribute.class("actions")], [
    html.button([attribute.class("primary"), attribute.type_("submit")], [
      html.text("Submit survey"),
    ]),
    html.button([attribute.class("secondary"), attribute.type_("reset")], [
      html.text("Reset"),
    ]),
  ])
}

