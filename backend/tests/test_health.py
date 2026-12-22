import os

os.environ.setdefault("DATABASE_URL", "postgresql+psycopg://x@localhost:1/x")

from fastapi.testclient import TestClient

from app import main

client = TestClient(main.app)


def test_health():
    assert client.get("/health").json() == {"status": "ok"}


def test_ready_reports_outage(monkeypatch):
    def fail():
        raise ConnectionError

    monkeypatch.setattr(main, "check_db", fail)
    monkeypatch.setattr(main, "check_redis", lambda: None)
    r = client.get("/health/ready")
    assert r.status_code == 503
    assert r.json() == {"database": "down", "redis": "ok"}
