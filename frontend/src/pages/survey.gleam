import gleam/dict
import gleam/dynamic/decode.{type Decoder}
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import lustre
import lustre/attribute
import lustre/effect
import lustre/element
import lustre/element/html
import lustre/event
import rsvp

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

pub type Question {
  Question(id: String, prompt: String, help_text: String)
}

pub type Model {
  Model(
    questions: List(Question),
    loading: Bool,
    student_name: String,
    student_email: String,
    student_grade: String,
    answers: dict.Dict(String, Int),
    notes: String,
    submitted: Bool,
    error: Result(String, rsvp.Error),
  )
}

pub type Msg {
  QuestionsLoaded(Result(List(Question), rsvp.Error))
  SetName(String)
  SetEmail(String)
  SetGrade(String)
  SetAnswer(String, Int)
  SetNotes(String)
  Submit
  SubmitResponse(Result(String, rsvp.Error))
}

fn init(_flags) -> #(Model, effect.Effect(Msg)) {
  let model =
    Model(
      questions: [],
      loading: True,
      student_name: "",
      student_email: "",
      student_grade: "",
      answers: dict.new(),
      notes: "",
      submitted: False,
      error: Ok(""),
    )

  let effect = fetch_questions(on_response: QuestionsLoaded)
  #(model, effect)
}

fn fetch_questions(
  on_response handle_response: fn(Result(List(Question), rsvp.Error)) -> Msg,
) -> effect.Effect(Msg) {
  let url = "/api/questions"
  let decoder = decode.list(question_decoder())
  let handler = rsvp.expect_json(decoder, handle_response)
  rsvp.get(url, handler)
}

fn question_decoder() -> Decoder(Question) {
  use id <- decode.field("id", decode.string)
  use prompt <- decode.field("prompt", decode.string)
  use help_text <- decode.field("help_text", decode.string)

  decode.success(Question(id: id, prompt: prompt, help_text: help_text))
}

//@external(javascript, "./survey_ffi.mjs", "fetchQuestions")
//fn do_fetch_questions(
//  callback: fn(Result(List(Question), String)) -> Nil,
//) -> Nil

pub fn parse_questions(body: String) -> Result(List(Question), Nil) {
  // Simple JSON array parser for [{id: string, prompt: string, help_text: string}, ...]
  case string.starts_with(string.trim(body), "[") {
    False -> Error(Nil)
    True -> {
      let items = extract_json_objects(body)
      let questions =
        items
        |> list.filter_map(fn(obj) {
          case extract_json_fields(obj) {
            Ok(#(id, prompt, help_text)) ->
              Ok(Question(id: id, prompt: prompt, help_text: help_text))
            Error(_) -> Error(Nil)
          }
        })
      Ok(questions)
    }
  }
}

fn extract_json_objects(body: String) -> List(String) {
  // Extract individual objects from array
  body
  |> string.replace("[", "")
  |> string.replace("]", "")
  |> string.split("},{")
  |> list.map(fn(s) { "{" <> string.trim(s) <> "}" })
}

fn extract_json_fields(obj: String) -> Result(#(String, String, String), Nil) {
  let id = extract_json_string_value(obj, "id")
  let prompt = extract_json_string_value(obj, "prompt")
  let help_text = extract_json_string_value(obj, "help_text")

  case id, prompt, help_text {
    Ok(id), Ok(prompt), Ok(help_text) -> Ok(#(id, prompt, help_text))
    _, _, _ -> Error(Nil)
  }
}

fn extract_json_string_value(obj: String, key: String) -> Result(String, Nil) {
  let search_key = "\"" <> key <> "\":"
  case string.contains(obj, search_key) {
    False -> Error(Nil)
    True -> {
      case string.split_once(obj, search_key) {
        Ok(#(_, after)) -> {
          let trimmed = string.trim(after)
          case string.starts_with(trimmed, "\"") {
            False -> Error(Nil)
            True -> {
              let after_quote =
                string.slice(trimmed, 1, string.length(trimmed) - 1)
              case string.split_once(after_quote, "\"") {
                Ok(#(value, _)) -> Ok(value)
                Error(_) -> Error(Nil)
              }
            }
          }
        }
        Error(_) -> Error(Nil)
      }
    }
  }
}

fn update(model: Model, msg: Msg) -> #(Model, effect.Effect(Msg)) {
  case msg {
    QuestionsLoaded(Ok(questions)) -> {
      #(Model(..model, questions: questions, loading: False), effect.none())
    }

    QuestionsLoaded(Error(err)) -> {
      #(Model(..model, error: Error(err), loading: False), effect.none())
    }

    SetName(name) -> {
      #(Model(..model, student_name: name), effect.none())
    }

    SetEmail(email) -> {
      #(Model(..model, student_email: email), effect.none())
    }

    SetGrade(grade) -> {
      #(Model(..model, student_grade: grade), effect.none())
    }

    SetAnswer(question_id, value) -> {
      let new_answers = dict.insert(model.answers, question_id, value)
      #(Model(..model, answers: new_answers), effect.none())
    }

    SetNotes(notes) -> {
      #(Model(..model, notes: notes), effect.none())
    }

    Submit -> {
      #(Model(..model, submitted: True, error: Ok("")), effect.none())
    }

    SubmitResponse(Ok(msg)) -> {
      #(Model(..model, submitted: True, error: Ok(msg)), effect.none())
    }

    SubmitResponse(Error(err)) -> {
      #(Model(..model, error: Error(err)), effect.none())
    }
  }
}

fn view(model: Model) -> element.Element(Msg) {
  case model.loading {
    True ->
      html.div([attribute.class("container")], [
        html.div([attribute.class("card")], [
          html.p([], [element.text("Loading questions...")]),
        ]),
      ])

    False ->
      case model.submitted {
        True -> view_thanks()
        False -> view_form(model)
      }
  }
}

fn view_thanks() -> element.Element(Msg) {
  html.div([attribute.class("container")], [
    html.div([attribute.class("card")], [
      html.h1([], [element.text("Thank you!")]),
      html.p([], [element.text("Your survey has been submitted.")]),
      html.p([], [
        html.a([attribute.href("/")], [element.text("Back to home")]),
      ]),
    ]),
  ])
}

fn view_form(model: Model) -> element.Element(Msg) {
  html.div([attribute.class("container")], [
    html.div([attribute.class("card")], [
      html.h1([], [element.text("Student Readiness Inventory")]),
      html.p([], [
        element.text(
          "Please complete the survey below. Your answers help us understand student needs and improve support.",
        ),
      ]),
      html.form([event.on_submit(fn(_) { Submit })], [
        // Student info section
        html.fieldset([], [
          html.legend([], [element.text("Student info")]),
          html.label([attribute.for("student_name")], [element.text("Name")]),
          html.input([
            attribute.id("student_name"),
            attribute.type_("text"),
            attribute.required(True),
            event.on_input(SetName),
          ]),
          html.label([attribute.for("student_email")], [element.text("Email")]),
          html.input([
            attribute.id("student_email"),
            attribute.type_("email"),
            attribute.required(True),
            event.on_input(SetEmail),
          ]),
          html.label([attribute.for("student_grade")], [
            element.text("Grade / Year"),
          ]),
          html.select(
            [
              attribute.id("student_grade"),
              attribute.required(True),
              event.on_change(SetGrade),
            ],
            [
              html.option([attribute.value("")], "Select…"),
              html.option([attribute.value("9")], "9"),
              html.option([attribute.value("10")], "10"),
              html.option([attribute.value("11")], "11"),
              html.option([attribute.value("12")], "12"),
              html.option(
                [attribute.value("college")],
                "College / Adult learner",
              ),
            ],
          ),
        ]),
        // Questions section - FETCHED AT RUNTIME
        html.fieldset([], [
          html.legend([], [element.text("Readiness questions")]),
          ..list.map(model.questions, render_question(model, _))
        ]),
        // Notes section
        html.fieldset([], [
          html.legend([], [element.text("Notes (optional)")]),
          html.label([attribute.for("notes")], [
            element.text("Anything else you'd like us to know?"),
          ]),
          html.textarea(
            [
              attribute.id("notes"),
              attribute.placeholder("Optional…"),
              event.on_input(SetNotes),
            ],
            model.notes,
          ),
        ]),
        // Actions
        html.div([attribute.class("actions")], [
          html.button([attribute.class("primary"), attribute.type_("submit")], [
            element.text("Submit survey"),
          ]),
          html.button([attribute.type_("reset")], [element.text("Reset")]),
        ]),
      ]),
      case model.error {
        Ok(text) -> html.text(text)
        Error(_) -> html.div([attribute.class("message")], [element.text("")])
      },
    ]),
  ])
}

fn render_question(model: Model, question: Question) -> element.Element(Msg) {
  let current_value = dict.get(model.answers, question.id) |> result.unwrap(0)

  html.div([attribute.class("question")], [
    html.label([], [element.text(question.prompt)]),
    html.div([attribute.class("help")], [element.text(question.help_text)]),
    html.div(
      [attribute.class("likert")],
      [1, 2, 3, 4, 5]
        |> list.map(fn(value) {
          html.label([], [
            html.input([
              attribute.type_("radio"),
              attribute.name(question.id),
              attribute.value(int.to_string(value)),
              attribute.checked(current_value == value),
              event.on_change(fn(_) { SetAnswer(question.id, value) }),
            ]),
            element.text(int.to_string(value)),
          ])
        }),
    ),
  ])
}
