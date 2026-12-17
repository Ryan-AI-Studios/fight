# Independent feedback on the laptop

For critical decisions about architecture, ports, monetization, privacy, performance, production assets or an expensive change of direction, ask Claude Code Fable and Antigravity Gemini 4 Neon Medium independently. Use the same short public-safe brief. Include measured evidence, competing choices and what would change the decision. Ask for failure modes and a falsifiable test. Never feed them credentials, private logs or restricted platform material.

## Architecture fallback

Check `claude auth status` locally, then `claude -p --restricted --model fable --tools "" --strict-mcp-config --no-session-persistence -- "/usage"`, `agy models` and `agy usage`. Check Fable's own window as well as session and shared capacity. Check both Gemini windows. Treat model absence, access failure, exhausted included usage or a failed consultation as unavailable. For architecture decisions substitute OpenCode **Ollama Cloud DeepSeek V4.1 Flash 1214** for the missing advisor. Preserve any successful answer.

| Fable | Neon | Independent perspectives to request |
| --- | --- | --- |
| Available | Available | Fable and Neon |
| Unavailable | Available | DeepSeek and Neon |
| Available | Unavailable | Fable and DeepSeek |
| Unavailable | Unavailable | DeepSeek once. Record the missing second opinion. |

Apply the owner's no-extra-cost limit to every route. Check [Ollama usage](https://ollama.com/settings/usage) and [included credits](https://ollama.com/pricing) before sending a brief. If capacity cannot be verified, record the gap. Do not draw on paid overages or enable billing. The PR reviewer order below is separate.

Run from the checkout root with a new ignored directory per decision. Place the vetted question in brief.md inside that directory. Set the three availability flags from the checks above. This PowerShell example assumes the directory exists and the brief is ready.

```powershell
$policy = node --input-type=module -e "import {SETTINGS} from './tools/review-pr.mjs';console.log(JSON.stringify(SETTINGS))"
if ($LASTEXITCODE -ne 0 -or !$policy) { throw 'Missing review policy' }
Push-Location .local/advice/topic -ErrorAction Stop
try {
    $brief = Get-Content -Raw brief.md -ErrorAction Stop
    if (!$brief -or (Test-Path opencode.jsonc)) { throw 'Use a fresh topic directory and a vetted brief' }
    if ($fableAvailable) {
        claude -p --restricted --model fable --tools "" --strict-mcp-config --output-format json -- $brief | Set-Content fable.json
        if ($LASTEXITCODE -eq 0) {
            $reply = Get-Content -Raw fable.json | ConvertFrom-Json
            if (!$reply.is_error -and $reply.result -and ($reply.modelUsage.PSObject.Properties.Name -match '^claude-fable-')) {
                $reply.result | Set-Content fable.md
            }
        }
    }
    if ($neonAvailable) {
        $answer = agy --model gemini-4-neon-medium --sandbox --disable-slash-commands --settings $policy --print-timeout 90s --print $brief
        if ($LASTEXITCODE -eq 0 -and $answer) { $answer | Set-Content neon.md }
    }
    if ($deepseekIncluded -and (!(Test-Path fable.md) -or !(Test-Path neon.md))) {
        $model = 'ollama-cloud/deepseek-v4.1-flash:1214'
        '{"permissions":[{"action":"*","resource":"*","effect":"deny"}],"policies":[{"action":"tool.use","resource":"*","effect":"deny"}]}' | Set-Content -Encoding utf8NoBOM opencode.jsonc
        if ((opencode --standalone models) -contains $model) {
            $answer = opencode --standalone run --model $model --archived -- $brief
            if ($LASTEXITCODE -eq 0 -and $answer) { $answer | Set-Content deepseek.md }
        }
    }
} finally { Pop-Location }
```

Check exit status, expected model, quota errors and substantive replies separately. Keep the brief and both answers in ignored Markdown files. For a material disagreement, send a concise anonymized counterargument and new evidence back in a numbered follow-up, preserving prior answers. Avoid resuming the latest unrelated CLI session. Verify suggestions yourself. Record the chosen trade-off, rejected advice and next experiment in the relevant project decision or handoff. Raw transcripts stay local.

## Cleanup after routing tests

Use `node tools/clean-fixtures.mjs --dry-run` to preview leftover mock directories and omit the flag to remove them. Local verification also clears matching leftovers older than 24 hours after a successful run. CI skips this housekeeping. The [cleaner](../../../../tools/clean-fixtures.mjs) only considers `.local/advice/fixture-<32 lowercase hex digits>` and `routing-<32 lowercase hex digits>` with the known mock layout and contents. Unknown files, actual review text and links leave the directory untouched. Keep real briefs and responses in named decision folders.

Broad PowerShell cleanup was blocked on this laptop. Use the scoped command after mock tests. If a fixture remains, inspect its contents and update the [safety test](../../../../tools/tests/clean-fixtures.test.mjs) alongside any intentional mock format change.

## PR review

The laptop integrator starts with Gemini 4 Neon Medium. A fresh five-hour window can coexist with zero weekly capacity. When `agy usage` reports 0% remaining for either limit, the wrapper automatically checks [headless Claude Code Sonnet](../../../../tools/review-sonnet.mjs) before sending the diff. It uses a Claude subscription login, checks `/usage`, and skips at 95% used or above for the session, all-model week or a reported Sonnet week. This buffer is a project precaution. Never enable extra usage. Fable's separate allowance does not govern Sonnet. Run in restricted mode without tools, MCP or session persistence. Do not retry on another service after submitting a prompt. If usage output changes, verify the format using redacted fixtures before changing the parser.

The owner also allows OpenCode with `ollama-cloud/deepseek-v4.1-flash:1214` for fallback review. OpenCode 2.5.1 rejects `opencode models ollama`. Run `opencode models` and filter the results for that exact ID. This is a cloud provider. The model list alone cannot establish included capacity. Use this route manually only when usage and isolation are verified. Give it the same public diff scope, disable tools and keep auto-approval off. Do not change the owner's OpenCode configuration. The review stays advisory when no route is available.

After opening or materially updating a public same-repository PR, the laptop integrator runs `node tools/review-pr.mjs 1 --dry-run` with the actual number. Inspect SHA and paths. Omit `--dry-run` for automatic reviewer selection. For a large or mixed PR specify paths after `--`, for example `node tools/review-pr.mjs 1 -- game/simulation/match_session.gd`. Save the output under ignored `.local/advice/`. Report the actual reviewer and partial coverage. The command fetches published commits into a temporary bare repository. It rejects unsupported paths, likely credentials, binary patches and oversized prompts. It never posts, approves or merges. Check findings against the exact revision. Keep credentials off CI and untrusted PR runners.

The installed agy warns that planning mode has no effect with slash commands disabled. Omit the mode flag. Use the restricted [settings in the wrapper](../../../../tools/review-pr.mjs), sandbox, explicit tool denials and disabled credit fallback. Do not bypass a permission or quota failure. See [Antigravity settings](https://antigravity.google/docs/settings/) and [permissions](https://antigravity.google/docs/permissions/?tab=cli).
