pub type Question {
  Question(id: String, prompt: String, help_text: String)
}

// NOTE: This is a starter set. Replace these with your official Student Readiness
// Inventory survey items.
pub fn all() -> List(Question) {
  [
    Question(
      id: "q1_confidence",
      prompt: "I feel confident about my ability to succeed in my classes.",
      help_text: "1 = Strongly disagree, 5 = Strongly agree",
    ),
    Question(
      id: "q2_time_management",
      prompt: "I manage my time well and can keep up with deadlines.",
      help_text: "1 = Strongly disagree, 5 = Strongly agree",
    ),
    Question(
      id: "q3_study_habits",
      prompt: "I have study habits that work well for me.",
      help_text: "1 = Strongly disagree, 5 = Strongly agree",
    ),
    Question(
      id: "q4_support",
      prompt: "I know where to get help if I am struggling.",
      help_text: "1 = Strongly disagree, 5 = Strongly agree",
    ),
    Question(
      id: "q5_goals",
      prompt: "I have clear goals for this term.",
      help_text: "1 = Strongly disagree, 5 = Strongly agree",
    ),
  ]
}
