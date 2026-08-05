"""API-key auth path (active). Reads XAI_API_KEY from settings/env."""

from fastapi import HTTPException, status

from app.config import Settings, get_settings


def require_xai_api_key(settings: Settings | None = None) -> str:
    """Return the configured xAI API key or raise 503 if missing."""
    cfg = settings or get_settings()
    key = cfg.xai_api_key.strip()
    if not key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=(
                "XAI_API_KEY is not set. Add it to server/.env or the process env. "
                "OAuth login is stubbed and not available yet."
            ),
        )
    return key
