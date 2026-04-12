import gleam/dynamic/decode
import shared.{type QuestionSummary, question_summary_decoder}

pub type Submission {
  Submission(
    student_name: String,
    student_email: String,
    student_grade: String,
    // todo: read answers as List(Question)
    // need to create subset/new version of Question that has id, prompt, and answer fields
    // possibly using Option(String) for answer field
    questions: List(QuestionSummary),
    notes: String,
  )
}

pub type DecodeError {
  MissingField(String)
}

pub fn survey_decoder() -> decode.Decoder(Submission) {
  use student_name <- decode.field("student_name", decode.string)
  use student_email <- decode.field("student_email", decode.string)
  use student_grade <- decode.field("student_grade", decode.string)
  use questions <- decode.field(
    "questions",
    decode.list(question_summary_decoder()),
  )
  use notes <- decode.field("notes", decode.string)
  decode.success(Submission(
    student_name,
    student_email,
    student_grade,
    questions,
    notes,
  ))
}
