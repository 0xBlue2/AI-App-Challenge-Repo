export function fetchQuestions(callback) {
  fetch('/api/questions')
    .then(response => response.json())
    .then(data => callback({Ok: data}))
    .catch(error => callback({Error: error.message}))
    ;
}
