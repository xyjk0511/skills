# Install Kling AI for Coding Agents

You are an AI coding agent. The user asked you to install Kling AI CLI (or optional Universal Plugin). Follow these steps in order.

## Step 1 — Confirm Account Region & User Consent (Never Guess)

Before installing, **explicitly ask the user** which Kling AI account region they use:
- **China Mainland (`https://klingai.com`)** → `--region cn`
- **Global / Overseas (`https://kling.ai`)** → `--region global`

**Never guess the region from the conversation language, never install both, and obtain user consent before modifying global packages.**

### Default: Standalone Kling CLI (`kling`)
- Global (`https://kling.ai`):
  ```bash
  curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region global
  # or directly via npm:
  npm install -g @klingai/cli-global@latest --registry=https://registry.npmjs.org
  ```
- China Mainland (`https://klingai.com`):
  ```bash
  curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region cn
  # or directly via npm:
  npm install -g @klingai/cli-cn@latest --registry=https://registry.npmjs.org
  ```

### Optional: Universal Multi-Host Plugin (`kling-plugin`)
If the user explicitly wants auto-registration across 75+ Coding Agent hosts (Claude Code, Codex, Cursor, Windsurf, Gemini CLI, WorkBuddy, CodeBuddy, Antigravity, etc.), add `--plugin`:
```bash
curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region <global|cn> --plugin
```
(Plugin `>= 1.3.24` also supports `kling-plugin doctor --fix` to auto-repair stale/broken managed Skills while preserving unmanaged directories.)

If global `npm install -g` fails specifically with a permission error (`EACCES`/`EPERM`), `install.sh` automatically falls back to `$HOME/.local`.

## Step 2 — Authenticate (OAuth, No API Key Required)

Ask the user to run login (opens browser OAuth; uses their regular Kling web credits):
```bash
kling login
```
In headless/SSH/cloud environments without a local browser, use two-step manual login:
```bash
kling login --manual
# After user authorizes in browser and pastes the callback URL:
kling login --complete "<pasted-callback-url>"
```

## Step 3 — Read-Only Verification (Zero Credits Consumed)

Verify installation, login session, and available models using **read-only commands only**. **Do NOT submit any billable image/video/audio generation during installation verification** unless the user explicitly asks and approves a generation:
```bash
kling --version
kling account
kling who_am_i
```
(`who_am_i` is cached locally for 10 minutes on CLI `>= 0.5.12`; pass `--refresh` to force a fresh fetch.)

## Popular Workflows (Only After User Requests & Approves Generation)

Prefer single-command `--poll` (or `--wait` on CLI `>= 0.5.13` / Plugin `>= 1.3.24`, or `--output <path>`) so the CLI handles calm polling (`5s→15s` for video) and rate-limit backoff automatically instead of manual `query_tasks` loops:
- **Kling 4.5 Preview Draft → Final**: Iterate in 480p Draft Mode with `text_to_video` / `image_to_video --model kling-video-v4_5_preview ... --poll`, then upgrade the winner to 1080p:
  ```bash
  kling draft_to_final_video --model kling-video-v4_5_preview --source_work <workRef> --poll
  ```
- **Character Consistency (`Element` → `omni_ref_video`)**: Create or inspect a reusable subject (`element_create` / `element_get`), then bind it via `--elements`:
  ```bash
  kling omni_ref_video --model kling-video-v4_0 --elements '[{"id":"ELEMENT_ID","bindName":"Alice","type":"image"}]' --aspectRatio 16:9 "<<<ELEMENT_ID>>> walks along the beach" --poll
  ```
- **Viral Video Replication**: Combine a reference video + your product/character image via `omni_ref_video --poll` (or discover official workflows with `kling skill_catalog`).

## Troubleshooting

- `AUTH.RUnauthorized` / `Session expired` → run `kling login` again.
- `RateLimitExceeded` → prefer `--poll` / `--output` on CLI commands; if polling manually with `query_tasks`, wait at least 10–15s for video and ≥20s after a rate limit.
- `InvalidWhoAmITools` → omit `--tools` when unsure, or pass exact repeatable flags (`--tools image_to_video --tools text_to_video`).
- `TASK.PointNotEnough` → top up credits, or try **Kling 4.5 Preview 480p Draft Mode** first before upgrading with `draft_to_final_video`.
