import gleam/string

pub fn survey_shell() -> String {
  "<!doctype html>
<html lang=\"en\">
  <head>
    <meta charset=\"utf-8\" />
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\" />
    <title>Student Readiness Inventory</title>
    <style>
      :root { color-scheme: light; }
      body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Arial, sans-serif; margin: 0; background: #f6f7fb; color: #111827; }
      .container { max-width: 900px; margin: 0 auto; padding: 32px 16px; }
      .card { background: white; border: 1px solid #e5e7eb; border-radius: 12px; padding: 20px; box-shadow: 0 8px 24px rgba(17,24,39,0.06); }
      h1 { font-size: 24px; margin: 0 0 8px; }
      p { margin: 0 0 16px; color: #374151; }
      fieldset { border: 1px solid #e5e7eb; border-radius: 10px; padding: 14px; margin: 16px 0; }
      legend { padding: 0 8px; font-weight: 600; }
      label { display: block; font-weight: 600; margin: 12px 0 6px; }
      input[type=\"text\"], input[type=\"email\"], select, textarea {
        width: 100%; box-sizing: border-box; padding: 10px 12px; border-radius: 10px;
        border: 1px solid #d1d5db; background: #fff;
      }
      textarea { min-height: 90px; }
      .help { font-size: 13px; color: #6b7280; margin-top: 4px; }
      .likert { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 8px; margin-top: 10px; }
      .likert label { font-weight: 500; margin: 0; padding: 10px; border: 1px solid #e5e7eb; border-radius: 10px; text-align: center; cursor: pointer; user-select: none; }
      .likert input { margin-right: 6px; }
      .actions { display: flex; gap: 10px; margin-top: 18px; }
      button { appearance: none; border: 0; border-radius: 10px; padding: 10px 14px; font-weight: 700; cursor: pointer; }
      .primary { background: #2563eb; color: white; }
      .secondary { background: #e5e7eb; color: #111827; }
      .footer { margin-top: 14px; font-size: 13px; color: #6b7280; }
    </style>
  </head>
  <body>
    <div id=\"app\"></div>
    <script type=\"module\" src=\"/assets/boot.js\"></script>
  </body>
</html>"
}

pub fn js_missing_hint() -> String {
  string.join(
    [
      "Frontend JS not found.",
      "",
      "Build the frontend and copy it into backend/priv/static/app.js and backend/priv/static/boot.js.",
      "See README for the build script.",
    ],
    "\n",
  )
}
