import gleam/json
import simplifile
import wisp

import shared

pub fn get_questions(_req: wisp.Request) -> wisp.Response {
  // Read questions from file
  case simplifile.read("./priv/questions.txt") {
    Ok(content) -> {
      case shared.parse(content) {
        Ok(questions) -> {
          // Convert to JSON
          let json_questions =
            json.array(questions, fn(q: shared.Question) {
              json.object([
                #("id", json.string(q.id)),
                #("prompt", json.string(q.prompt)),
                #("help_text", json.string(q.help_text)),
                #("question_type", json.string(q.question_type)),
              ])
            })

          let json_body = json.to_string(json_questions)

          wisp.response(200)
          |> wisp.set_header("content-type", "application/json")
          |> wisp.set_body(wisp.Text(json_body))
        }
        Error(_) -> {
          wisp.response(500)
          |> wisp.set_header("content-type", "application/json")
          |> wisp.set_body(wisp.Text(
            "{\"error\": \"Failed to parse questions\"}",
          ))
        }
      }
    }
    Error(_) -> {
      wisp.response(500)
      |> wisp.set_header("content-type", "application/json")
      |> wisp.set_body(wisp.Text("{\"error\": \"Questions file not found\"}"))
    }
  }
}
