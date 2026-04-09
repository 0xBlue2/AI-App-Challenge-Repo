import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

import survey/questions

pub type Submission {
  Submission(
    student_name: String,
    student_email: String,
    student_grade: String,
    answers: Dict(String, Int),
    notes: String,
  )
}

pub type DecodeError {
  MissingField(String)
  InvalidInt(field: String, value: String)
}

pub fn decode(
  values: List(#(String, String)),
) -> Result(Submission, DecodeError) {
  let dict = dict.from_list(values)

  required(dict, "student_name")
  |> result.try(fn(student_name) {
    required(dict, "student_email")
    |> result.try(fn(student_email) {
      required(dict, "student_grade")
      |> result.map(fn(student_grade) {
        let notes = dict.get(dict, "notes") |> result.unwrap("")

        let answers =
          questions.all()
          |> list.fold(dict.new(), fn(acc, q) {
            case dict.get(dict, q.id) {
              Ok(raw) ->
                case int.parse(raw) {
                  Ok(n) -> dict.insert(acc, q.id, n)
                  Error(_) -> acc
                }

              Error(_) -> acc
            }
          })

        Submission(
          student_name: student_name,
          student_email: student_email,
          student_grade: student_grade,
          answers: answers,
          notes: notes,
        )
      })
    })
  })
}

fn required(
  values: Dict(String, String),
  key: String,
) -> Result(String, DecodeError) {
  case dict.get(values, key) {
    Ok(v) ->
      case string.trim(v) {
        "" -> Error(MissingField(key))
        trimmed -> Ok(trimmed)
      }

    Error(_) -> Error(MissingField(key))
  }
}
