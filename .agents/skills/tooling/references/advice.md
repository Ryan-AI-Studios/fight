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

The laptop integrator starts with Gemini 4 Neon Medium. A fresh five-hour window can coexist with zero weekly capacity. When `agy usage` reports 0% remaining for either limit, the wrapper automatically checks [headless Claude Code Sonnet](../../../../tools/review-sonnet.mjs) before sending the diff. It uses a Claude subscription login, checks `/usage`, and skips at 95% used or above for the session, all-model week or a reported Sonnet week. This buffer is a project precaution. Never enable extra usage. Fable's separate allowance does not govern Sonnet. Run in restricted mode without tools, MCP or session persistence. Do not retry on another service after submitting a prompt. If usage output changes, verify the format using redacted fixtures before changing the parser.

The owner also allows OpenCode with `ollama-cloud/deepseek-v4.1-flash:1214` for fallback review. OpenCode 2.5.1 rejects `opencode models ollama`. Run `opencode models` and filter the results for that exact ID. This is a cloud provider. The model list alone cannot establish included capacity. Use this route manually only when usage and isolation are verified. Give it the same public diff scope, disable tools and keep auto-approval off. Do not change the owner's OpenCode configuration. The review stays advisory when no route is available.

After opening or materially updating a public same-repository PR, the laptop integrator runs `node tools/review-pr.mjs 1 --dry-run` with the actual number. Inspect SHA and paths. Omit `--dry-run` for automatic reviewer selection. For a large or mixed PR specify paths after `--`, for example `node tools/review-pr.mjs 1 -- game/simulation/match_session.gd`. Save the output under ignored `.local/advice/`. Report the actual reviewer and partial coverage. The command fetches published commits into a temporary bare repository. It rejects unsupported paths, likely credentials, binary patches and oversized prompts. It never posts, approves or merges. Check findings against the exact revision. Keep credentials off CI and untrusted PR runners.

The installed agy warns that planning mode has no effect with slash commands disabled. Omit the mode flag. Use the restricted [settings in the wrapper](../../../../tools/review-pr.mjs), sandbox, explicit tool denials and disabled credit fallback. Do not bypass a permission or quota failure. See [Antigravity settings](https://antigravity.google/docs/settings/) and [permissions](https://antigravity.google/docs/permissions/?tab=cli).
