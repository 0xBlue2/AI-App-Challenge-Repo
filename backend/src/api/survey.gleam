import gleam/dynamic/decode
import gleam/http
import gleam/http/response
import gleam/io
import gleam/string
import wisp

import survey/schema

pub fn post_survey(req: wisp.Request) -> wisp.Response {
  use <- wisp.require_method(req, http.Post)
  use survey_data <- wisp.require_json(req)

  case decode.run(survey_data, schema.survey_decoder()) {
    Ok(submission) -> {
      io.println("=== survey submission ===")
      io.println("name=" <> submission.student_name)
      io.println("email=" <> submission.student_email)
      io.println("grade=" <> submission.student_grade)
      io.println("notes=" <> string.trim(submission.notes))
      io.println("questions=" <> string.inspect(submission.questions))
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
