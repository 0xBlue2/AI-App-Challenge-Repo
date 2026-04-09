import * as $lustre from "../lustre/lustre.mjs";
import * as $attribute from "../lustre/lustre/attribute.mjs";
import * as $html from "../lustre/lustre/element/html.mjs";
import { Ok, toList, makeError } from "./gleam.mjs";

const FILEPATH = "src\\ai_app_challenge_frontend.gleam";

function student_info() {
  return $html.fieldset(
    toList([]),
    toList([
      $html.legend(toList([]), toList([$html.text("Student info")])),
      $html.label(
        toList([$attribute.for$("student_name")]),
        toList([$html.text("Name")]),
      ),
      $html.input(
        toList([
          $attribute.id("student_name"),
          $attribute.name("student_name"),
          $attribute.type_("text"),
          $attribute.autocomplete("name"),
          $attribute.required(true),
        ]),
      ),
      $html.label(
        toList([$attribute.for$("student_email")]),
        toList([$html.text("Email")]),
      ),
      $html.input(
        toList([
          $attribute.id("student_email"),
          $attribute.name("student_email"),
          $attribute.type_("email"),
          $attribute.autocomplete("email"),
          $attribute.required(true),
        ]),
      ),
      $html.label(
        toList([$attribute.for$("student_grade")]),
        toList([$html.text("Grade / Year")]),
      ),
      $html.select(
        toList([
          $attribute.id("student_grade"),
          $attribute.name("student_grade"),
          $attribute.required(true),
        ]),
        toList([
          $html.option(toList([$attribute.value("")]), "Select…"),
          $html.option(toList([]), "9"),
          $html.option(toList([]), "10"),
          $html.option(toList([]), "11"),
          $html.option(toList([]), "12"),
          $html.option(toList([]), "College / Adult learner"),
        ]),
      ),
    ]),
  );
}

function radio(name, value) {
  return $html.label(
    toList([]),
    toList([
      $html.input(
        toList([
          $attribute.type_("radio"),
          $attribute.name(name),
          $attribute.value(value),
          $attribute.required(true),
        ]),
      ),
      $html.text(value),
    ]),
  );
}

function question(id, prompt, help_text) {
  return $html.div(
    toList([]),
    toList([
      $html.label(toList([]), toList([$html.text(prompt)])),
      $html.div(
        toList([$attribute.class$("help")]),
        toList([$html.text(help_text)]),
      ),
      $html.div(
        toList([$attribute.class$("likert")]),
        toList([
          radio(id, "1"),
          radio(id, "2"),
          radio(id, "3"),
          radio(id, "4"),
          radio(id, "5"),
        ]),
      ),
    ]),
  );
}

function readiness_questions() {
  return $html.fieldset(
    toList([]),
    toList([
      $html.legend(toList([]), toList([$html.text("Readiness questions")])),
      question(
        "q1_confidence",
        "I feel confident about my ability to succeed in my classes.",
        "1 = Strongly disagree, 5 = Strongly agree",
      ),
      question(
        "q2_time_management",
        "I manage my time well and can keep up with deadlines.",
        "1 = Strongly disagree, 5 = Strongly agree",
      ),
      question(
        "q3_study_habits",
        "I have study habits that work well for me.",
        "1 = Strongly disagree, 5 = Strongly agree",
      ),
      question(
        "q4_support",
        "I know where to get help if I am struggling.",
        "1 = Strongly disagree, 5 = Strongly agree",
      ),
      question(
        "q5_goals",
        "I have clear goals for this term.",
        "1 = Strongly disagree, 5 = Strongly agree",
      ),
    ]),
  );
}

function notes() {
  return $html.fieldset(
    toList([]),
    toList([
      $html.legend(toList([]), toList([$html.text("Notes (optional)")])),
      $html.label(
        toList([$attribute.for$("notes")]),
        toList([$html.text("Anything else you'd like us to know?")]),
      ),
      $html.textarea(
        toList([
          $attribute.id("notes"),
          $attribute.name("notes"),
          $attribute.placeholder("Optional…"),
        ]),
        "",
      ),
    ]),
  );
}

function actions() {
  return $html.div(
    toList([$attribute.class$("actions")]),
    toList([
      $html.button(
        toList([$attribute.class$("primary"), $attribute.type_("submit")]),
        toList([$html.text("Submit survey")]),
      ),
      $html.button(
        toList([$attribute.class$("secondary"), $attribute.type_("reset")]),
        toList([$html.text("Reset")]),
      ),
    ]),
  );
}

function view() {
  return $html.div(
    toList([$attribute.class$("container")]),
    toList([
      $html.div(
        toList([$attribute.class$("card")]),
        toList([
          $html.h1(
            toList([]),
            toList([$html.text("Student Readiness Inventory")]),
          ),
          $html.p(
            toList([]),
            toList([
              $html.text(
                "Please complete the survey below. Your answers help us understand student needs and improve support.",
              ),
            ]),
          ),
          $html.form(
            toList([$attribute.method("POST"), $attribute.action("/api/survey")]),
            toList([
              student_info(),
              readiness_questions(),
              notes(),
              actions(),
              $html.div(
                toList([$attribute.class$("footer")]),
                toList([
                  $html.text(
                    "This is a prototype. Submissions are logged on the server.",
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    ]),
  );
}

export function main() {
  let app = $lustre.element(view());
  let $ = $lustre.start(app, "#app", undefined);
  if (!($ instanceof Ok)) {
    throw makeError(
      "let_assert",
      FILEPATH,
      "ai_app_challenge_frontend",
      7,
      "main",
      "Pattern match failed, no pattern matched the value.",
      { value: $, start: 119, end: 168, pattern_start: 130, pattern_end: 135 }
    )
  }
  return undefined;
}
