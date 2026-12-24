# Install Kling AI for Coding Agents

You are an AI coding agent. The user asked you to install Kling AI (Plugin / CLI / Skills). Follow these steps in order.

## Step 1 — Pick Region & Install

Ask the user only if the region is unclear (otherwise default to **Global** for English prompts and **CN** for Chinese prompts):

- **Global (`https://kling.ai`)** — recommended universal plugin (auto-registers Skills across Claude Code, Codex, Cursor, Windsurf, Gemini CLI, OpenCode, WorkBuddy, CodeBuddy, Antigravity, Kiro, Trae, Qoder, and 75+ hosts + installs shared `kling-plugin` CLI):
  ```bash
  curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region global
  ```
  Or directly via npm:
  ```bash
  npm install -g @klingai/plugin-global@latest
  ```
- **China Mainland (`https://klingai.com`)**:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/klingai-tech/skills/main/install.sh | sh -s -- --region cn
  ```
  Or directly via npm:
  ```bash
  npm install -g @klingai/plugin-cn@latest
  ```

If global `npm install -g` fails due to permissions (no `sudo`), `install.sh` automatically falls back to a user-local prefix (`$HOME/.local`).

Verify CLI installation:
```bash
kling-plugin --version
```

## Step 2 — Authenticate (OAuth, No API Key Required)

Ask the user to run login (opens browser OAuth; uses their regular Kling web credits):
```bash
kling-plugin login
```
In headless/SSH/cloud environments without a local browser, use two-step manual login:
```bash
kling-plugin login --manual
# After user authorizes in browser and pastes the callback URL:
kling-plugin login --complete "<pasted-callback-url>"
```

Verify session & credits:
```bash
kling-plugin account
```

## Step 3 — Verify Capabilities & Run First Generation

Check live models and credits (cached locally for 10 minutes; pass `--refresh` to force refresh):
```bash
kling-plugin who_am_i
```

Prefer single-command `--wait` (alias of `--poll`) so the CLI handles calm polling and rate-limit backoff automatically instead of manual `query_tasks` loops:
```bash
kling-plugin text_to_image --model kling-image-v4_0 "minimalist studio ceramic cup on warm stone, soft daylight" --wait --output ./kling-test.png
```

## Popular One-Line Workflows (Viral Remix & Production Chains)

- **Viral Video Replication**: Drop a reference clip + your product/character image and replicate the camera motion & pacing via `omni_ref_video --wait` (or discover official viral workflows with `kling-plugin skill_catalog`).
- **Kling 4.5 Preview Draft → Final**: Iterate fast in 480p Draft Mode with `--model kling-video-v4_5_preview ... --wait`, then upgrade the winner to 1080p with `draft_to_final_video --source_work <workRef> --wait`.
- **Character Consistency**: Create a reusable subject with `element_create`, then lock identity across shots with `omni_ref_video --element <elementId> --wait`.

## Troubleshooting

- `AUTH.RUnauthorized` / `Session expired` → run `kling-plugin login` again.
- `RateLimitExceeded` → always pass `--wait` / `--poll` on CLI commands; never loop `query_tasks` faster than 15s.
- `InvalidWhoAmITools` → omit `--tools` when unsure, or pass exact tool names (e.g. `--tools image_to_video --tools text_to_video`).
- `TASK.PointNotEnough` → top up credits, or try **Kling 4.5 Preview 480p Draft Mode** first before upgrading with `draft_to_final_video`.
