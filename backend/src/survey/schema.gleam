import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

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

        // Collect all answer values (any key starting with 'q' is an answer)
        let answers =
          dict
          |> dict.to_list
          |> list.fold(dict.new(), fn(acc, pair) {
            let #(key, raw) = pair
            case string.starts_with(key, "q") {
              True ->
                case int.parse(raw) {
                  Ok(n) -> dict.insert(acc, key, n)
                  Error(_) -> acc
                }
              False -> acc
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
