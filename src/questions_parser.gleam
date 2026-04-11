import gleam/list
import gleam/string

pub type Question {
  Question(id: String, prompt: String, help_text: String, question_type: String)
}

pub type ParseError {
  InvalidFormat(String)
}

/// Parse questions from plain text format.
/// Format: each question is 4 lines (id, prompt, help, type) separated by "---"
/// Lines starting with "#" are comments and ignored.
pub fn parse(content: String) -> Result(List(Question), ParseError) {
  let lines =
    content
    |> string.split("\n")
    |> list.filter(fn(line) {
      let trimmed = string.trim(line)
      // Filter out empty lines and comments
      trimmed != "" && !string.starts_with(trimmed, "#")
    })

  parse_questions(lines, [])
}

fn parse_questions(
  lines: List(String),
  acc: List(Question),
) -> Result(List(Question), ParseError) {
  case lines {
    [] -> Ok(list.reverse(acc))
    
    ["---", ..rest] -> parse_questions(rest, acc)
    
    [id, prompt, help_text, question_type, ..rest] -> {
      let question =
        Question(
          id: string.trim(id),
          prompt: string.trim(prompt),
          help_text: string.trim(help_text),
          question_type: string.trim(question_type),
        )
      parse_questions(rest, [question, ..acc])
    }
    
    _ -> Error(InvalidFormat("Incomplete question definition"))
  }
}

pub fn all(content: String) -> Result(List(Question), ParseError) {
  parse(content)
}
