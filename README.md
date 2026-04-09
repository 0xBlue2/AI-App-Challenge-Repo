# ai_app_challenge

[![Package Version](https://img.shields.io/hexpm/v/ai_app_challenge)](https://hex.pm/packages/ai_app_challenge)
[![Hex Docs](https://img.shields.io/badge/hex-docs-ffaff3)](https://hexdocs.pm/ai_app_challenge/)

```sh
gleam add ai_app_challenge@1
```
```gleam
import ai_app_challenge

pub fn main() -> Nil {
  // TODO: An example of the project in use
}
```

Further documentation can be found at <https://hexdocs.pm/ai_app_challenge>.

## Development

```sh
gleam run   # Run the project
gleam test  # Run the tests
```

## Survey website (backend)

This repo now includes a small Gleam (BEAM) backend that serves a plain HTML form and receives submissions.

- **Form page**: `GET /survey`
- **API endpoint**: `POST /api/survey` (expects `application/x-www-form-urlencoded`, logs to terminal)

Run it locally:

```sh
cd backend
gleam deps download
gleam run
```

Then open `http://localhost:8000/survey`.

## Survey UI in Lustre (A1)

The survey page is now rendered by a Lustre (JS) frontend, but it still submits using a **normal HTML form POST** to the backend.

Build and copy the frontend assets into the backend:

```powershell
.\scripts\build_frontend.ps1
```

Then start the backend (`cd backend; gleam run`) and open `http://localhost:8000/survey`.

### Graceful shutdown (dev)

When the backend starts it prints a one-time **Quit URL**. Open it in a browser (or `Invoke-WebRequest` it) to stop the server gracefully.
