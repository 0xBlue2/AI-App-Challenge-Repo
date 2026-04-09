import gleam/erlang/process
import gleam/io
import mist
import wisp
import wisp/wisp_mist

import survey/router

pub fn main() {
  // For dev only. In production, load this from an env var or secret store.
  let secret_key_base = "dev-only-change-me"
  let shutdown_token = wisp.random_string(24)

  io.println("Dev shutdown token: " <> shutdown_token)
  io.println("Quit URL: http://127.0.0.1:8000/__quit?token=" <> shutdown_token)

  let assert Ok(_) =
    fn(req) { router.handle_request(req, shutdown_token) }
    |> wisp_mist.handler(secret_key_base)
    |> mist.new
    |> mist.port(8000)
    |> mist.start

  process.sleep_forever()
}
