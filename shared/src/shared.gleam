// Helper functions and types for working with the questions/survey data

import gleam/dynamic/decode
import gleam/list
import gleam/option.{type Option}
import gleam/string

pub type Question {
  Question(
    id: String,
    prompt: String,
    help_text: String,
    question_type: String,
    answer: Option(String),
  )
}

pub type QuestionSummary {
  QuestionSummary(id: String, prompt: String, question_type: String)
}

pub type ParseError {
  InvalidFormat(String)
}

// Currently unused
pub fn question_decoder() -> decode.Decoder(Question) {
  use id <- decode.field("id", decode.string)
  use prompt <- decode.field("prompt", decode.string)
  use help_text <- decode.field("help_text", decode.string)
  use question_type <- decode.field("question_type", decode.string)
  use answer <- decode.field("answer", decode.optional(decode.string))
  decode.success(Question(id, prompt, help_text, question_type, answer))
}

pub fn question_summary_decoder() -> decode.Decoder(QuestionSummary) {
  use id <- decode.field("id", decode.string)
  use prompt <- decode.field("prompt", decode.string)
  use question_type <- decode.field("question_type", decode.string)
  decode.success(QuestionSummary(id, prompt, question_type))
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
      trimmed != "" && trimmed != "---" && !string.starts_with(trimmed, "#")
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
          answer: option.None,
        )
      parse_questions(rest, [question, ..acc])
    }

    _ -> Error(InvalidFormat("Incomplete question definition"))
  }
}
