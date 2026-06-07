"""Popula o banco com dados de demonstracao (idempotente)."""
from sqlmodel import Session, select

from app.core.database import engine
from app.core.security import hash_password
from app.models.models import (
    Incident,
    IncidentSource,
    IncidentStatus,
    MonitoredArea,
    Report,
    ReportStatus,
    ReportType,
    Role,
    User,
)


def seed() -> None:
    with Session(engine) as session:
        existing = session.exec(select(User)).first()
        if existing:
            return  # ja populado

        cidadao = User(
            name="Edu Cidadao",
            email="cidadao@sentinela.app",
            hashed_password=hash_password("sentinela123"),
            role=Role.citizen,
            points=30,
        )
        agente = User(
            name="Agente Defesa Civil",
            email="defesa@sentinela.app",
            hashed_password=hash_password("sentinela123"),
            role=Role.civil_defense,
        )
        session.add(cidadao)
        session.add(agente)
        session.commit()
        session.refresh(cidadao)

        session.add_all(
            [
                Report(
                    user_id=cidadao.id,
                    latitude=-15.78,
                    longitude=-47.92,
                    type=ReportType.smoke,
                    description="Fumaca densa proxima a rodovia BR-153.",
                    status=ReportStatus.pending,
                ),
                Report(
                    user_id=cidadao.id,
                    latitude=-12.60,
                    longitude=-55.70,
                    type=ReportType.fire,
                    description="Fogo ativo em area de cerrado.",
                    status=ReportStatus.pending,
                ),
            ],
        )
        session.add_all(
            [
                Incident(
                    title="Foco critico - Serra do Cipo",
                    latitude=-19.30,
                    longitude=-43.60,
                    frp=132.0,
                    severity="critica",
                    status=IncidentStatus.field,
                    source=IncidentSource.satellite,
                    notes="Tres nucleos populacionais em raio de 10 km.",
                ),
                Incident(
                    title="Frente de fogo - Pantanal MS",
                    latitude=-18.00,
                    longitude=-56.60,
                    frp=78.0,
                    severity="alta",
                    status=IncidentStatus.analysis,
                    source=IncidentSource.satellite,
                ),
            ],
        )
        session.add(
            MonitoredArea(
                user_id=cidadao.id,
                name="Fazenda Sao Jorge - GO",
                latitude=-16.10,
                longitude=-49.30,
                radius_km=40,
            ),
        )
        session.commit()


if __name__ == "__main__":
    from app.core.database import create_db_and_tables

    create_db_and_tables()
    seed()
    print("Banco criado e populado.")  # noqa: T201
