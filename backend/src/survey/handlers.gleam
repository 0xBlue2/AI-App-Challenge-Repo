import gleam/erlang/process
import gleam/http/response
import gleam/io
import gleam/list
import gleam/string
import wisp

import graceful_shutdown
import survey/form_html
import survey/schema
import survey/shell_html

pub fn get_survey(_req: wisp.Request) -> wisp.Response {
  response.new(200)
  |> response.set_header("content-type", "text/html; charset=utf-8")
  |> response.set_body(wisp.Text(shell_html.survey_shell()))
}

pub fn get_thanks(_req: wisp.Request) -> wisp.Response {
  response.new(200)
  |> response.set_header("content-type", "text/html; charset=utf-8")
  |> response.set_body(wisp.Text(form_html.thanks_page()))
}

pub fn get_favicon(_req: wisp.Request) -> wisp.Response {
  // Browsers commonly request /favicon.ico by default.
  // Returning 204 avoids noise without needing a binary .ico asset.
  response.new(204)
  |> response.set_header("content-type", "image/x-icon")
  |> response.set_body(wisp.Text(""))
}

pub fn get_quit(req: wisp.Request, shutdown_token: String) -> wisp.Response {
  let qs = wisp.get_query(req)

  case list.key_find(qs, "token") {
    Ok(token) if token == shutdown_token -> {
      process.spawn(fn() {
        process.sleep(100)
        graceful_shutdown.stop_soon()
      })

      response.new(200)
      |> response.set_header("content-type", "text/plain; charset=utf-8")
      |> response.set_body(wisp.Text("Shutting down...\n"))
    }

    _ -> {
      response.new(403)
      |> response.set_header("content-type", "text/plain; charset=utf-8")
      |> response.set_body(wisp.Text("Forbidden\n"))
    }
  }
}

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
