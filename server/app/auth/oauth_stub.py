"""
Grok / xAI OAuth login — stub only.

Real SuperGrok / accounts.x.ai OAuth (device code or PKCE) is not implemented.
Until then, the server uses XAI_API_KEY for all Grok API calls.
"""

from fastapi import APIRouter
from pydantic import BaseModel, Field

router = APIRouter(prefix="/auth", tags=["auth"])


class AuthStatusResponse(BaseModel):
    mode: str = Field(description="Active auth mode for Grok API calls")
    oauth_available: bool = False
    api_key_configured: bool
    message: str


class OAuthStartResponse(BaseModel):
    status: str = "not_implemented"
    detail: str
    next_steps: list[str]


@router.get("/status", response_model=AuthStatusResponse)
def auth_status() -> AuthStatusResponse:
    from app.config import get_settings

    cfg = get_settings()
    has_key = cfg.has_api_key
    return AuthStatusResponse(
        mode="api_key" if has_key else "none",
        oauth_available=False,
        api_key_configured=has_key,
        message=(
            "Using XAI_API_KEY for Grok API."
            if has_key
            else "No credentials. Set XAI_API_KEY or complete OAuth when implemented."
        ),
    )


@router.post("/oauth/start", response_model=OAuthStartResponse)
def oauth_start() -> OAuthStartResponse:
    """Placeholder for future Grok OAuth (device code / PKCE)."""
    return OAuthStartResponse(
        status="not_implemented",
        detail=(
            "Grok OAuth login is not wired yet. "
            "Use XAI_API_KEY in env / GitHub secret for development."
        ),
        next_steps=[
            "Create a key at https://console.x.ai",
            "Export XAI_API_KEY or put it in server/.env",
            "Later: implement accounts.x.ai device-code or PKCE flow here",
        ],
    )


@router.get("/oauth/callback")
def oauth_callback() -> dict:
    """Placeholder OAuth redirect target."""
    return {
        "status": "not_implemented",
        "detail": "OAuth callback is a stub. No tokens are exchanged.",
    }
