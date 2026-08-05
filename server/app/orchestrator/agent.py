"""
Grok orchestrator: 1 model + 1 built-in tool (web_search).

Uses the OpenAI-compatible Responses API at api.x.ai.
web_search runs server-side on xAI — no local tool execution loop.
"""

from __future__ import annotations

from typing import Any

from openai import OpenAI

from app.config import Settings

# Exactly one tool for this MVP.
WEB_SEARCH_TOOL: dict[str, Any] = {"type": "web_search"}


def _extract_text(response: Any) -> str:
    """Best-effort plain text from a Responses API result."""
    text = getattr(response, "output_text", None)
    if text:
        return str(text)

    chunks: list[str] = []
    for item in getattr(response, "output", None) or []:
        item_type = getattr(item, "type", None)
        if item_type == "message":
            for part in getattr(item, "content", None) or []:
                part_type = getattr(part, "type", None)
                if part_type in ("output_text", "text"):
                    value = getattr(part, "text", None)
                    if value:
                        chunks.append(str(value))
    return "".join(chunks)


def _extract_citations(response: Any) -> list[str]:
    citations = getattr(response, "citations", None)
    if not citations:
        return []
    out: list[str] = []
    for c in citations:
        if isinstance(c, str):
            out.append(c)
        else:
            url = getattr(c, "url", None) or (c.get("url") if isinstance(c, dict) else None)
            if url:
                out.append(str(url))
    return out


def run_orchestrator(
    *,
    message: str,
    api_key: str,
    settings: Settings,
    system: str | None = None,
) -> dict[str, Any]:
    """
    Run one orchestrator turn with web_search enabled.

    Returns a serializable dict: answer, model, citations, raw metadata.
    """
    client = OpenAI(api_key=api_key, base_url=settings.xai_base_url)

    input_items: list[dict[str, Any]] = []
    if system:
        input_items.append({"role": "system", "content": system})
    input_items.append({"role": "user", "content": message})

    response = client.responses.create(
        model=settings.xai_model,
        input=input_items,
        tools=[WEB_SEARCH_TOOL],
    )

    answer = _extract_text(response)
    citations = _extract_citations(response)

    usage = None
    if getattr(response, "usage", None) is not None:
        u = response.usage
        usage = {
            "input_tokens": getattr(u, "input_tokens", None),
            "output_tokens": getattr(u, "output_tokens", None),
            "total_tokens": getattr(u, "total_tokens", None),
        }

    return {
        "answer": answer,
        "model": settings.xai_model,
        "tools": ["web_search"],
        "citations": citations,
        "response_id": getattr(response, "id", None),
        "usage": usage,
    }
