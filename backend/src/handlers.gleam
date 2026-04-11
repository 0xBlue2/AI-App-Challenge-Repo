import gleam/erlang/process
import gleam/http/response
import gleam/list
import simplifile
import wisp

import graceful_shutdown

pub fn get_survey(_req: wisp.Request) -> wisp.Response {
  case simplifile.read("../frontend/dist/index.html") {
    Ok(html) -> {
      response.new(200)
      |> response.set_header("content-type", "text/html; charset=utf-8")
      |> response.set_body(wisp.Text(html))
    }
    Error(_) -> {
      response.new(500)
      |> response.set_header("content-type", "text/plain; charset=utf-8")
      |> response.set_body(wisp.Text(
        "Frontend not built. Run: cd frontend && gleam build",
      ))
    }
  }
}

pub fn get_thanks(_req: wisp.Request) -> wisp.Response {
  case simplifile.read("../frontend/dist/thanks.html") {
    Ok(html) -> {
      response.new(200)
      |> response.set_header("content-type", "text/html; charset=utf-8")
      |> response.set_body(wisp.Text(html))
    }
    Error(_) -> {
      response.new(500)
      |> response.set_header("content-type", "text/plain; charset=utf-8")
      |> response.set_body(wisp.Text(
        "Thanks page HTML not found. Run build script.",
      ))
    }
  }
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
