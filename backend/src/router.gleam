import gleam/http
import wisp

import api/questions
import api/survey
import handlers

pub fn handle_request(
  req: wisp.Request,
  shutdown_token: String,
) -> wisp.Response {
  use <- wisp.rescue_crashes
  use req <- wisp.handle_head(req)
  // Serve frontend build artifacts (bundled app)
  use <- wisp.serve_static(req, under: "", from: "../frontend/dist")

  let segments = wisp.path_segments(req)

  case req.method, segments {
    http.Get, [] -> wisp.redirect(to: "/survey")
    http.Get, ["favicon.ico"] -> handlers.get_favicon(req)
    http.Get, ["survey"] -> handlers.get_survey(req)
    http.Get, ["survey", "thanks"] -> handlers.get_thanks(req)
    http.Get, ["__quit"] -> handlers.get_quit(req, shutdown_token)
    http.Get, ["api", "questions"] -> questions.get_questions(req)
    http.Post, ["api", "survey"] -> survey.post_survey(req)
    _, _ -> wisp.not_found()
  }
}
