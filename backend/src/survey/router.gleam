import filepath
import gleam/http
import wisp

import survey/handlers

pub fn handle_request(
  req: wisp.Request,
  shutdown_token: String,
) -> wisp.Response {
  use <- wisp.rescue_crashes
  use req <- wisp.handle_head(req)
  let assert Ok(priv) = wisp.priv_directory("ai_app_challenge_backend")
  let static_dir = filepath.join(priv, "static")
  // Serve JS module dependencies from the root (e.g. /prelude.mjs, /gleam_stdlib/*).
  use <- wisp.serve_static(req, under: "", from: static_dir)
  use <- wisp.serve_static(
    req,
    under: "/lustre",
    from: filepath.join(static_dir, "lustre"),
  )
  use <- wisp.serve_static(req, under: "/assets", from: static_dir)

  let segments = wisp.path_segments(req)

  case req.method, segments {
    http.Get, [] -> wisp.redirect(to: "/survey")
    http.Get, ["favicon.ico"] -> handlers.get_favicon(req)
    http.Get, ["survey"] -> handlers.get_survey(req)
    http.Get, ["survey", "thanks"] -> handlers.get_thanks(req)
    http.Get, ["__quit"] -> handlers.get_quit(req, shutdown_token)
    http.Post, ["api", "survey"] -> handlers.post_survey(req)
    _, _ -> wisp.not_found()
  }
}
