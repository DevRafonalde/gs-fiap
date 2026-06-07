import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

logger = logging.getLogger("sentinela")

from app.api.routers import (
    areas,
    auth,
    env,
    events,
    fires,
    geo,
    incidents,
    layers,
    reports,
    stats,
)
from app.core.config import settings
from app.core.database import create_db_and_tables
from app.seed import seed


@asynccontextmanager
async def lifespan(app: FastAPI):
    # P0: alerta se a SECRET_KEY ainda for o valor padrao de desenvolvimento.
    if settings.secret_key == "dev-secret-change-me":
        logger.warning(
            "SECRET_KEY usando valor padrao de desenvolvimento. "
            "Defina SECRET_KEY no .env antes de ir para producao.",
        )
    create_db_and_tables()
    seed()
    yield


app = FastAPI(
    title=settings.app_name,
    version=settings.app_version,
    description=(
        "Backend do Sentinela - monitoramento de queimadas com dados de "
        "satelite (NASA FIRMS), clima (Open-Meteo), eventos (NASA EONET) e "
        "apoio territorial (OpenStreetMap). Global Solution FIAP - Space Connect."
    ),
    lifespan=lifespan,
)

# P0: nao combinar allow_credentials=True com origem "*" (invalido em navegador).
# A API usa Bearer token (nao cookies), entao credentials pode ficar desligado
# quando a origem e curinga.
_wildcard = settings.cors_origins_list == ["*"]
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=not _wildcard,
    allow_methods=["*"],
    allow_headers=["*"],
)

for r in (auth, reports, incidents, areas, fires, events, env, geo, layers, stats):
    app.include_router(r.router)


@app.get("/", tags=["root"])
def root() -> dict:
    return {
        "app": settings.app_name,
        "version": settings.app_version,
        "docs": "/docs",
        "firms_demo_mode": settings.firms_demo_mode,
    }


@app.get("/health", tags=["root"])
def health() -> dict:
    return {"status": "ok"}
