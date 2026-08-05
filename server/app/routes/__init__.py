from fastapi import APIRouter

from app.auth.oauth_stub import router as oauth_router
from app.routes.chat import router as chat_router
from app.routes.health import router as health_router

api_router = APIRouter()
api_router.include_router(health_router)
api_router.include_router(oauth_router)
api_router.include_router(chat_router)
