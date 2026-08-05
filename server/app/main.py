"""
FastAPI entrypoint for the Grok orchestrator server.

Run from the server/ directory:
  uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
"""

from fastapi import FastAPI

from app import __version__
from app.routes import api_router

app = FastAPI(
    title="anyapp Grok Server",
    description=(
        "Python backend: Grok orchestrator (1 agent) + web_search (1 tool). "
        "Auth today: XAI_API_KEY. OAuth login is stubbed."
    ),
    version=__version__,
)

app.include_router(api_router)


@app.get("/")
def root() -> dict:
    return {
        "service": "anyapp-grok-server",
        "version": __version__,
        "docs": "/docs",
        "health": "/health",
        "orchestrate": "POST /v1/orchestrate",
        "auth_status": "GET /auth/status",
    }
