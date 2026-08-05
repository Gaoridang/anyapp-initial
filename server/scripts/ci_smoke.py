#!/usr/bin/env python3
"""
CI smoke for the Grok server (no local key required on the agent host).

Env:
  XAI_API_KEY   — required when --live is set
  XAI_MODEL     — optional (default grok-4.5)
  XAI_BASE_URL  — optional

Usage:
  python scripts/ci_smoke.py              # import + health + auth (no paid call)
  python scripts/ci_smoke.py --live       # also POST /v1/orchestrate (uses secret key)
"""

from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

# Allow `python scripts/ci_smoke.py` from server/
ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


def _mask(value: str, keep: int = 4) -> str:
    if not value:
        return "(empty)"
    if len(value) <= keep * 2:
        return "***"
    return f"{value[:keep]}…{value[-keep:]}"


def main() -> int:
    parser = argparse.ArgumentParser(description="Grok server CI smoke")
    parser.add_argument(
        "--live",
        action="store_true",
        help="Call Grok API via POST /v1/orchestrate (costs tokens)",
    )
    parser.add_argument(
        "--message",
        default="In one short sentence: what is xAI?",
        help="Prompt used with --live",
    )
    args = parser.parse_args()

    # Import after path fix
    from fastapi.testclient import TestClient

    from app.main import app

    key = os.environ.get("XAI_API_KEY", "").strip()
    print("=== anyapp Grok server smoke ===")
    print(f"XAI_API_KEY present: {bool(key)} ({_mask(key) if key else 'n/a'})")
    print(f"XAI_MODEL: {os.environ.get('XAI_MODEL', 'grok-4.5')}")
    print(f"live: {args.live}")

    client = TestClient(app)

    r = client.get("/health")
    print(f"GET /health -> {r.status_code} {r.json()}")
    if r.status_code != 200:
        print("FAIL: health")
        return 1

    r = client.get("/auth/status")
    print(f"GET /auth/status -> {r.status_code} {r.json()}")
    if r.status_code != 200:
        print("FAIL: auth status")
        return 1

    # Without key, orchestrate must be 503 (config gate works).
    if not key:
        r = client.post("/v1/orchestrate", json={"message": "ping"})
        print(f"POST /v1/orchestrate (no key) -> {r.status_code}")
        if r.status_code != 503:
            print("FAIL: expected 503 without XAI_API_KEY")
            return 1
        if args.live:
            print("FAIL: --live requires XAI_API_KEY in the environment")
            return 1
        print("OK (offline smoke)")
        return 0

    if not args.live:
        print("OK (offline smoke; pass --live to hit Grok API)")
        return 0

    r = client.post(
        "/v1/orchestrate",
        json={"message": args.message},
    )
    print(f"POST /v1/orchestrate -> {r.status_code}")
    if r.status_code != 200:
        # Never dump secrets; body may still be useful for debugging errors.
        body = r.text
        if len(body) > 800:
            body = body[:800] + "…"
        print(f"FAIL body: {body}")
        return 1

    data = r.json()
    answer = (data.get("answer") or "").strip()
    preview = answer[:240] + ("…" if len(answer) > 240 else "")
    print(f"model: {data.get('model')}")
    print(f"tools: {data.get('tools')}")
    print(f"citations: {len(data.get('citations') or [])}")
    print(f"response_id: {data.get('response_id')}")
    print(f"answer_preview: {preview!r}")
    if not answer:
        print("FAIL: empty answer")
        return 1

    print("OK (live smoke)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
