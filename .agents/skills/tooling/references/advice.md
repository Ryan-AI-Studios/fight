# Independent feedback on the laptop

For critical decisions about architecture, ports, monetization, privacy, performance, production assets or an expensive change of direction, ask Claude Code Fable and Antigravity Gemini 4 Neon Medium independently. Use the same short public-safe brief. Include measured evidence, competing choices and what would change the decision. Ask for failure modes and a falsifiable test. Never feed them credentials, private logs or restricted platform material.

Check `claude auth status` locally, then `claude -p --restricted --model fable --tools "" --strict-mcp-config --no-session-persistence -- "/usage"`, `agy models` and `agy usage`. Require available included usage. Avoid API billing, top-ups, alternate paid routes and uncontrolled retry loops. If a tool is unavailable, record which perspective is missing. Keep working on independent tasks.

Run from the checkout root with a new ignored directory per decision. Place the vetted question in brief.md inside that directory. This PowerShell example assumes the directory exists and the brief is ready.

```powershell
$policy = node --input-type=module -e "import {SETTINGS} from './tools/review-pr.mjs';console.log(JSON.stringify(SETTINGS))"
Push-Location .local/advice/topic
try {
    $brief = Get-Content -Raw brief.md
    claude -p --restricted --model fable --tools "" --strict-mcp-config --output-format json -- $brief | Set-Content fable.json
    if ($LASTEXITCODE -eq 0) { (Get-Content -Raw fable.json | ConvertFrom-Json).result | Set-Content fable.md }
    agy --model gemini-4-neon-medium --sandbox --disable-slash-commands --settings $policy --print-timeout 90s --print $brief | Set-Content neon.md
} finally { Pop-Location }
```

Check exit status, expected model, quota errors and substantive replies separately. Keep the brief and both answers in ignored Markdown files. For a material disagreement, send a concise anonymized counterargument and new evidence back in a numbered follow-up, preserving prior answers. Avoid resuming the latest unrelated CLI session. Verify suggestions yourself. Record the chosen trade-off, rejected advice and next experiment in the relevant project decision or handoff. Raw transcripts stay local.

## PR review

Check both remaining Gemini limits. A fresh five-hour window can coexist with zero weekly capacity. The wrapper checks the tab-separated `agy usage` rows before submitting the prompt and skips exhausted or unrecognized limits. A dry run only checks scope and size. If a CLI update changes the output, verify the new format with a redacted fixture before changing the parser. Keep the review advisory when either window is exhausted.

After opening or materially updating a public same-repository PR, the laptop integrator runs `node tools/review-pr.mjs 1 --dry-run` with the actual number. Inspect SHA and paths. Omit `--dry-run` for Neon when included capacity remains. For a large or mixed PR specify paths after `--`, for example `node tools/review-pr.mjs 1 -- game/simulation/match_session.gd`. Report partial coverage. The command fetches published commits into a temporary bare repository. It rejects unsupported paths, likely credentials, binary patches and oversized prompts. It never posts, approves or merges. Check findings against the exact revision. Keep credentials off CI and untrusted PR runners.

The installed agy warns that planning mode has no effect with slash commands disabled. Omit the mode flag. Use the restricted [settings in the wrapper](../../../../tools/review-pr.mjs), sandbox, explicit tool denials and disabled credit fallback. Do not bypass a permission or quota failure. See [Antigravity settings](https://antigravity.google/docs/settings/) and [permissions](https://antigravity.google/docs/permissions/?tab=cli).
