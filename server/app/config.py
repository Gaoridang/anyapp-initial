from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Runtime settings. Load from env / .env (never hardcode secrets)."""

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    xai_api_key: str = ""
    xai_base_url: str = "https://api.x.ai/v1"
    xai_model: str = "grok-4.5"
    host: str = "0.0.0.0"
    port: int = 8000

    @property
    def has_api_key(self) -> bool:
        return bool(self.xai_api_key.strip())


@lru_cache
def get_settings() -> Settings:
    return Settings()
