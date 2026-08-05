# anyapp Grok Server

FastAPI backend for Grok:

| Piece | Status |
|-------|--------|
| Auth | **`XAI_API_KEY`** (active). OAuth endpoints are **stubs**. |
| Orchestrator | **1** agent — model `grok-4.5` (override with `XAI_MODEL`) |
| Tool | **1** — built-in `web_search` (runs on xAI) |

Base URL for the API: `https://api.x.ai/v1` (OpenAI-compatible Responses API).

## Where to put `XAI_API_KEY`

| Environment | Where | Notes |
|-------------|--------|--------|
| **This project (Windows agent)** | **GitHub Actions secret** `XAI_API_KEY` | Preferred. Do not put the key on the Windows machine. |
| Optional local macOS/Linux | `server/.env` (gitignored) | Only if you run the server yourself |

Repo path: **Settings → Secrets and variables → Actions → `XAI_API_KEY`**.

## CI smoke (recommended on Windows)

No local key, no local server. Uses the repo secret on GitHub-hosted runners.

```powershell
# Live call (Grok + web_search) — needs secrets.XAI_API_KEY
gh workflow run server-smoke.yml -f live=true

# Offline only (import/health, no paid API)
gh workflow run server-smoke.yml -f live=false

# Watch latest run
gh run list --workflow=server-smoke.yml --limit 3
gh run watch
```

Workflow file: `.github/workflows/server-smoke.yml`  
Smoke script: `server/scripts/ci_smoke.py`

## Optional local run (not required for Windows agents)

```powershell
cd server
py -3 -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
# Only if you choose to keep a key locally (gitignored):
# copy .env.example .env  → set XAI_API_KEY=
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

- Swagger: http://127.0.0.1:8000/docs  
- Health: http://127.0.0.1:8000/health  

## Endpoints

| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/health` | Liveness + whether API key is set |
| `GET` | `/auth/status` | Active auth mode |
| `POST` | `/auth/oauth/start` | OAuth stub (501-style body, not implemented) |
| `GET` | `/auth/oauth/callback` | OAuth stub callback |
| `POST` | `/v1/orchestrate` | Grok + `web_search` |

### Orchestrate example

```powershell
curl -X POST http://127.0.0.1:8000/v1/orchestrate `
  -H "Content-Type: application/json" `
  -d "{\"message\": \"What is xAI? Summarize recent public news.\"}"
```

Response shape:

```json
{
  "answer": "...",
  "model": "grok-4.5",
  "tools": ["web_search"],
  "citations": ["https://..."],
  "response_id": "resp_...",
  "usage": { "input_tokens": 0, "output_tokens": 0, "total_tokens": 0 }
}
```

## OAuth (future)

`/auth/oauth/*` is intentionally a **placeholder**. When implemented, prefer SuperGrok / accounts.x.ai device-code or PKCE, then fall back to `XAI_API_KEY` for CI and headless agents.

## Layout

```text
server/
  app/
    main.py              # FastAPI app
    config.py            # settings from env
    auth/
      api_key.py         # XAI_API_KEY gate
      oauth_stub.py      # OAuth placeholders
    orchestrator/
      agent.py           # 1 orchestrator + web_search
    routes/
      health.py
      chat.py            # POST /v1/orchestrate
  requirements.txt
  .env.example
```
