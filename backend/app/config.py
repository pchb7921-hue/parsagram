from pathlib import Path

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=Path(__file__).resolve().parents[2] / ".env", extra="ignore")
    database_url: str
    jwt_secret: str = Field(min_length=32)
    redis_url: str = "redis://localhost:6379/0"


settings = Settings()
