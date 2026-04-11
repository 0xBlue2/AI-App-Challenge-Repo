import gleam/http/response
import gleam/io
import gleam/string
import wisp

import survey/schema

pub fn post_survey(req: wisp.Request) -> wisp.Response {
  use form <- wisp.require_form(req)

  case schema.decode(form.values) {
    Ok(submission) -> {
      io.println("=== survey submission ===")
      io.println("name=" <> submission.student_name)
      io.println("email=" <> submission.student_email)
      io.println("grade=" <> submission.student_grade)
      io.println("notes=" <> string.trim(submission.notes))
      io.println("answers=" <> string.inspect(submission.answers))
      io.println("========================")

      wisp.redirect(to: "/survey/thanks")
    }

    Error(err) -> {
      io.println("survey decode error: " <> string.inspect(err))

      response.new(400)
      |> response.set_header("content-type", "text/plain; charset=utf-8")
      |> response.set_body(wisp.Text("Bad request"))
    }
  }
}
