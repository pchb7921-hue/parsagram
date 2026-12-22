from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Session

from app.config import settings

args = {"connect_timeout": 2} if settings.database_url.startswith("postgresql") else {}
engine = create_engine(settings.database_url, pool_pre_ping=True, connect_args=args)


class Base(DeclarativeBase):
    pass


def get_db():
    with Session(engine) as session:
        yield session
