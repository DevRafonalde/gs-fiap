from collections.abc import Generator

from sqlmodel import Session, SQLModel, create_engine

from .config import settings

# check_same_thread=False e necessario para SQLite + FastAPI (multiplas threads).
_connect_args = (
    {"check_same_thread": False} if settings.database_url.startswith("sqlite") else {}
)

engine = create_engine(
    settings.database_url,
    echo=False,
    connect_args=_connect_args,
)


def create_db_and_tables() -> None:
    # Importa os modelos para que o SQLModel registre as tabelas.
    from app.models import models  # noqa: F401

    SQLModel.metadata.create_all(engine)


def get_session() -> Generator[Session, None, None]:
    with Session(engine) as session:
        yield session
