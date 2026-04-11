export function fetchQuestions(callback) {
  fetch("/api/questions")
    .then((response) => {
      if (!response.ok) {
        throw new Error(`HTTP error! status: ${response.status}`);
      }
      return response.json();
    })
    .then((data) => {
      // Convert JS array to Gleam List of Questions
      const questions = data.map((q) => ({
        id: q.id,
        prompt: q.prompt,
        help_text: q.help_text,
      }));
      callback(new Ok(questions));
    })
    .catch((error) => {
      callback(new Error(error.message || "Failed to fetch questions"));
    });
}

// Gleam Result wrapper
class Ok {
  constructor(value) {
    this.ok = value;
  }
}

class Error {
  constructor(value) {
    this.error = value;
  }
}
