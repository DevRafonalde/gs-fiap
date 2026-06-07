from datetime import datetime

from pydantic import BaseModel, EmailStr, Field

from app.models.models import (
    IncidentSource,
    IncidentStatus,
    ReportStatus,
    ReportType,
    Role,
)


# ---------- Auth ----------
class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: "UserRead"


class UserCreate(BaseModel):
    """Cadastro publico. So cria cidadaos: o papel de Defesa Civil e
    provisionado internamente (seed/admin), nunca auto-atribuido pelo cliente.
    """

    name: str = Field(min_length=1, max_length=120)
    email: EmailStr
    password: str = Field(min_length=6, max_length=128)


class UserLogin(BaseModel):
    email: EmailStr
    password: str


class UserRead(BaseModel):
    id: int
    name: str
    email: EmailStr
    role: Role
    points: int

    model_config = {"from_attributes": True}


# ---------- Reports ----------
class ReportCreate(BaseModel):
    latitude: float
    longitude: float
    type: ReportType = ReportType.fire
    description: str | None = None
    photo_url: str | None = None


class ReportModerate(BaseModel):
    status: ReportStatus  # validated ou rejected


class ReportRead(BaseModel):
    id: int
    user_id: int
    latitude: float
    longitude: float
    type: ReportType
    description: str | None
    photo_url: str | None
    status: ReportStatus
    created_at: datetime

    model_config = {"from_attributes": True}


# ---------- Incidents ----------
class IncidentCreate(BaseModel):
    title: str
    latitude: float
    longitude: float
    frp: float = 0.0
    severity: str = "moderada"
    source: IncidentSource = IncidentSource.satellite
    report_id: int | None = None
    notes: str | None = None


class IncidentStatusUpdate(BaseModel):
    status: IncidentStatus
    notes: str | None = None


class IncidentRead(BaseModel):
    id: int
    title: str
    latitude: float
    longitude: float
    frp: float
    severity: str
    status: IncidentStatus
    source: IncidentSource
    report_id: int | None
    notes: str | None
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}


# ---------- Monitored areas (watchlist) ----------
class MonitoredAreaCreate(BaseModel):
    name: str
    latitude: float
    longitude: float
    radius_km: float = 50.0


class MonitoredAreaRead(BaseModel):
    id: int
    name: str
    latitude: float
    longitude: float
    radius_km: float

    model_config = {"from_attributes": True}


# ---------- Stats ----------
class SeverityBreakdown(BaseModel):
    baixa: int = 0
    moderada: int = 0
    alta: int = 0
    critica: int = 0


class StatsRead(BaseModel):
    total_fires: int
    critical_fires: int
    total_frp: float
    by_severity: SeverityBreakdown
    reports_pending: int
    incidents_open: int


Token.model_rebuild()
