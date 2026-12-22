import logging

from fastapi import FastAPI, Response
from redis import Redis
from sqlalchemy import text

from app.auth import router
from app.config import settings
from app.db import engine

redis = Redis.from_url(settings.redis_url, socket_connect_timeout=2, socket_timeout=2)
app = FastAPI(title="Parsagram API")
app.include_router(router)


def check_db() -> None:
    with engine.connect() as conn:
        conn.execute(text("SELECT 1"))


def check_redis() -> None:
    redis.ping()


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/health/ready")
def ready(response: Response):
    result = {}
    for name, check in (("database", check_db), ("redis", check_redis)):
        try:
            check()
            result[name] = "ok"
        except Exception:
            logging.exception("%s check failed", name)
            result[name] = "down"
            response.status_code = 503
    return result
