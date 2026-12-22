import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session
from sqlalchemy.pool import StaticPool

from app import auth, main
from app.db import Base, get_db

USER = {"email": "A@example.com", "username": "Sara_1", "display_name": "سارا", "password": "password123"}


@pytest.fixture
def client():
    engine = create_engine("sqlite://", poolclass=StaticPool, connect_args={"check_same_thread": False})
    Base.metadata.create_all(engine)

    def db():
        with Session(engine) as s:
            yield s

    main.app.dependency_overrides = {get_db: db, auth.rate_limit: lambda: None}
    yield TestClient(main.app)
    main.app.dependency_overrides = {}


def bearer(tokens):
    return {"Authorization": "Bearer " + tokens["access_token"]}


def test_account_flow(client):
    tokens = client.post("/auth/register", json=USER).json()
    assert client.get("/me", headers=bearer(tokens)).json()["username"] == "sara_1"
    assert client.post("/auth/register", json=USER).status_code == 409
    body = {"username": "sara_2", "display_name": "Sara"}
    assert client.patch("/me", json=body, headers=bearer(tokens)).json()["username"] == "sara_2"
    old = {"refresh_token": tokens["refresh_token"]}
    new = client.post("/auth/refresh", json=old).json()
    assert client.post("/auth/refresh", json=old).status_code == 401
    assert client.get("/me", headers=bearer(tokens)).status_code == 401
    assert client.post("/auth/logout", headers=bearer(new)).status_code == 204
    assert client.get("/me", headers=bearer(new)).status_code == 401


def test_rejects_bad_input(client):
    assert client.post("/auth/register", json={**USER, "password": "short"}).status_code == 422
    assert client.post("/auth/login", json={"email": "no@example.com", "password": "x"}).status_code == 401
    assert client.get("/me").status_code == 401
