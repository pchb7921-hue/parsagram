import hashlib
import secrets
import uuid
from datetime import datetime, timedelta, timezone
from typing import Annotated

import jwt
from argon2 import PasswordHasher
from argon2.exceptions import VerificationError
from fastapi import APIRouter, Depends, HTTPException, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, EmailStr, Field, StringConstraints
from redis import Redis
from sqlalchemy import or_, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.config import settings
from app.db import get_db
from app.models import Profile, User, UserSession

router = APIRouter()
hasher = PasswordHasher()
DUMMY_HASH = hasher.hash("dummy-password")
redis = Redis.from_url(settings.redis_url, socket_connect_timeout=2, socket_timeout=2)
Db = Annotated[Session, Depends(get_db)]
Username = Annotated[str, StringConstraints(to_lower=True, pattern=r"^[a-zA-Z][a-zA-Z0-9_]{3,31}$")]
Name = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=64)]


class Register(BaseModel):
    email: EmailStr
    username: Username
    display_name: Name
    password: str = Field(min_length=8, max_length=128)


class Login(BaseModel):
    email: EmailStr
    password: str = Field(max_length=128)


class Refresh(BaseModel):
    refresh_token: str = Field(max_length=200)


class ProfileUpdate(BaseModel):
    username: Username
    display_name: Name


def now():
    return datetime.now(timezone.utc)


def digest(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()


def rate_limit(request: Request):
    key = f"rate:{request.url.path}:{request.client.host}"
    pipe = redis.pipeline()
    pipe.set(key, 0, ex=60, nx=True)
    pipe.incr(key)
    if pipe.execute()[1] > 10:
        raise HTTPException(429, "too_many_requests")


def issue(db: Session, user_id: uuid.UUID) -> dict:
    refresh = secrets.token_urlsafe(48)
    session = UserSession(id=uuid.uuid4(), user_id=user_id, refresh_token_hash=digest(refresh),
                          expires_at=now() + timedelta(days=30))
    db.add(session)
    db.commit()
    access = jwt.encode({"sub": str(user_id), "sid": str(session.id), "exp": now() + timedelta(minutes=15)},
                        settings.jwt_secret, algorithm="HS256")
    return {"access_token": access, "refresh_token": refresh}


def current(db: Db, cred: Annotated[HTTPAuthorizationCredentials | None, Depends(HTTPBearer(auto_error=False))]):
    try:
        claims = jwt.decode(cred.credentials if cred else "", settings.jwt_secret, algorithms=["HS256"])
        session = db.get(UserSession, uuid.UUID(claims["sid"]))
    except (jwt.PyJWTError, KeyError, ValueError):
        session = None
    if session is None or session.revoked_at is not None:
        raise HTTPException(401, "unauthorized")
    return session


Current = Annotated[UserSession, Depends(current)]


def public(user: User) -> dict:
    return {"email": user.email, "username": user.username, "display_name": user.profile.display_name}


@router.post("/auth/register", status_code=201, dependencies=[Depends(rate_limit)])
def register(body: Register, db: Db):
    user = User(id=uuid.uuid4(), email=body.email.lower(), username=body.username,
                password_hash=hasher.hash(body.password), profile=Profile(display_name=body.display_name))
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "email_or_username_taken")
    return issue(db, user.id)


@router.post("/auth/login", dependencies=[Depends(rate_limit)])
def login(body: Login, db: Db):
    user = db.scalar(select(User).where(User.email == body.email.lower()))
    try:
        hasher.verify(user.password_hash if user else DUMMY_HASH, body.password)
    except VerificationError:
        user = None
    if user is None:
        raise HTTPException(401, "invalid_credentials")
    return issue(db, user.id)


@router.post("/auth/refresh")
def refresh(body: Refresh, db: Db):
    # Single atomic update, so a refresh token can be used only once.
    user_id = db.scalar(update(UserSession).where(
        UserSession.refresh_token_hash == digest(body.refresh_token),
        UserSession.revoked_at.is_(None), UserSession.expires_at > now(),
    ).values(revoked_at=now()).returning(UserSession.user_id))
    if user_id is None:
        raise HTTPException(401, "invalid_refresh_token")
    return issue(db, user_id)


@router.post("/auth/logout", status_code=204)
def logout(session: Current, db: Db):
    session.revoked_at = now()
    db.commit()


@router.get("/me")
def me(session: Current, db: Db):
    return public(db.get(User, session.user_id))


@router.patch("/me")
def edit(body: ProfileUpdate, session: Current, db: Db):
    user = db.get(User, session.user_id)
    user.username = body.username
    user.profile.display_name = body.display_name
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(409, "email_or_username_taken")
    return public(user)
