from fastapi import APIRouter
from pydantic import BaseModel

from app import __version__
from app.config import get_settings

router = APIRouter(tags=["health"])


class HealthResponse(BaseModel):
    status: str
    version: str
    model: str
    api_key_configured: bool
    orchestrator: dict


@router.get("/health", response_model=HealthResponse)
def health() -> HealthResponse:
    cfg = get_settings()
    return HealthResponse(
        status="ok",
        version=__version__,
        model=cfg.xai_model,
        api_key_configured=cfg.has_api_key,
        orchestrator={
            "agents": 1,
            "tools": ["web_search"],
        },
    )
