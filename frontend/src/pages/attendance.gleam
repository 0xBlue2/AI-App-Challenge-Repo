import gleam/int
import gleam/list
import gleam/result
import lustre
import lustre/attribute
import lustre/effect
import lustre/element
import lustre/element/html
import lustre/event

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

pub type Class {
  Class(id: String, name: String, attended: Int, total: Int)
}

pub type Model {
  Model(classes: List(Class), message: String)
}

pub type Msg {
  IncrementAttendance(String)
  DecrementAttendance(String)
  SaveAttendance
  SubmitResponse(Result(String, String))
}

fn init(_flags) -> #(Model, effect.Effect(Msg)) {
  let model =
    Model(
      classes: [
        Class(id: "cs101", name: "Intro to CS", attended: 8, total: 12),
        Class(id: "math201", name: "Calculus II", attended: 10, total: 12),
        Class(id: "eng102", name: "English Comp", attended: 11, total: 12),
      ],
      message: "",
    )
  #(model, effect.none())
}

fn update(model: Model, msg: Msg) -> #(Model, effect.Effect(Msg)) {
  case msg {
    IncrementAttendance(class_id) -> {
      let new_classes =
        list.map(model.classes, fn(c) {
          case c.id == class_id {
            True -> Class(..c, attended: c.attended + 1)
            False -> c
          }
        })
      #(Model(..model, classes: new_classes), effect.none())
    }

    DecrementAttendance(class_id) -> {
      let new_classes =
        list.map(model.classes, fn(c) {
          case c.id == class_id && c.attended > 0 {
            True -> Class(..c, attended: c.attended - 1)
            False -> c
          }
        })
      #(Model(..model, classes: new_classes), effect.none())
    }

    SaveAttendance -> {
      let first_class =
        list.first(model.classes) |> result.unwrap(Class("", "", 0, 0))
      #(Model(..model, message: "Attendance saved!"), effect.none())
    }

    SubmitResponse(Ok(msg)) -> {
      #(Model(..model, message: msg), effect.none())
    }

    SubmitResponse(Error(err)) -> {
      #(Model(..model, message: "Error: " <> err), effect.none())
    }
  }
}

fn view(model: Model) -> element.Element(Msg) {
  html.div([attribute.class("attendance-tracker")], [
    html.h1([], [element.text("Attendance Tracker")]),
    html.p([], [
      element.text("Track which classes you're attending in real-time"),
    ]),
    html.div(
      [attribute.class("classes")],
      list.map(model.classes, render_class),
    ),
    html.button(
      [attribute.class("btn-primary"), event.on_click(SaveAttendance)],
      [element.text("Save Attendance")],
    ),
    case model.message {
      "" -> html.text("")
      msg -> html.div([attribute.class("message")], [element.text(msg)])
    },
  ])
}

fn render_class(class: Class) -> element.Element(Msg) {
  let percentage = class.attended * 100 / class.total

  html.div([attribute.class("class-item")], [
    html.h3([], [element.text(class.name)]),
    html.p([], [
      element.text(
        int.to_string(class.attended)
        <> "/"
        <> int.to_string(class.total)
        <> " ("
        <> int.to_string(percentage)
        <> "%)",
      ),
    ]),
    html.div([attribute.class("controls")], [
      html.button([event.on_click(DecrementAttendance(class.id))], [
        element.text("−"),
      ]),
      html.button([event.on_click(IncrementAttendance(class.id))], [
        element.text("+"),
      ]),
    ]),
  ])
}
