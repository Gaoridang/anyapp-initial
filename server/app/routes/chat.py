from typing import Any

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field

from app.auth.api_key import require_xai_api_key
from app.config import Settings, get_settings
from app.orchestrator.agent import run_orchestrator

router = APIRouter(prefix="/v1", tags=["orchestrator"])


class OrchestrateRequest(BaseModel):
    message: str = Field(..., min_length=1, description="User prompt for the Grok orchestrator")
    system: str | None = Field(
        default=None,
        description="Optional system instruction",
    )


class OrchestrateResponse(BaseModel):
    answer: str
    model: str
    tools: list[str]
    citations: list[str] = Field(default_factory=list)
    response_id: str | None = None
    usage: dict[str, Any] | None = None


@router.post("/orchestrate", response_model=OrchestrateResponse)
def orchestrate(
    body: OrchestrateRequest,
    settings: Settings = Depends(get_settings),
) -> OrchestrateResponse:
    """
    1 orchestrator (Grok) + 1 tool (built-in web_search).

    Auth: XAI_API_KEY (OAuth stubbed).
    """
    api_key = require_xai_api_key(settings)
    try:
        result = run_orchestrator(
            message=body.message,
            api_key=api_key,
            settings=settings,
            system=body.system,
        )
    except Exception as exc:  # noqa: BLE001 — surface provider errors cleanly
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Grok API error: {exc}",
        ) from exc

    return OrchestrateResponse(**result)
