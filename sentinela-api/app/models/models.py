from datetime import datetime, timezone
from enum import Enum

from sqlmodel import Field, SQLModel


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


class Role(str, Enum):
    citizen = "citizen"            # cidadao
    civil_defense = "civil_defense"  # defesa civil


class ReportType(str, Enum):
    fire = "fire"          # fogo ativo
    smoke = "smoke"        # fumaca
    dense_smoke = "dense_smoke"  # fumaca densa


class ReportStatus(str, Enum):
    pending = "pending"      # aguardando validacao
    validated = "validated"  # validado pela defesa civil
    rejected = "rejected"    # recusado


class IncidentStatus(str, Enum):
    analysis = "analysis"      # em analise
    field = "field"            # equipe em campo
    controlled = "controlled"  # controlada


class IncidentSource(str, Enum):
    satellite = "satellite"            # detectado por satelite (FIRMS)
    citizen_report = "citizen_report"  # originado de reporte cidadao


class User(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    name: str
    email: str = Field(index=True, unique=True)
    hashed_password: str
    role: Role = Field(default=Role.citizen)
    points: int = Field(default=0)  # gamificacao (reportes validados)
    created_at: datetime = Field(default_factory=_utcnow)


class Report(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)
    latitude: float
    longitude: float
    type: ReportType = Field(default=ReportType.fire)
    description: str | None = None
    photo_url: str | None = None
    status: ReportStatus = Field(default=ReportStatus.pending, index=True)
    created_at: datetime = Field(default_factory=_utcnow)


class Incident(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    title: str
    latitude: float
    longitude: float
    frp: float = Field(default=0.0)        # potencia radiativa (MW)
    severity: str = Field(default="moderada")
    status: IncidentStatus = Field(default=IncidentStatus.analysis, index=True)
    source: IncidentSource = Field(default=IncidentSource.satellite)
    report_id: int | None = Field(default=None, foreign_key="report.id")
    notes: str | None = None
    created_at: datetime = Field(default_factory=_utcnow)
    updated_at: datetime = Field(default_factory=_utcnow)


class MonitoredArea(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)
    name: str
    latitude: float
    longitude: float
    radius_km: float = Field(default=50.0)
    created_at: datetime = Field(default_factory=_utcnow)
