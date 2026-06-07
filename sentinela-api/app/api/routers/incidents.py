from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlmodel import Session, select

from app.api.deps import get_current_user, require_civil_defense
from app.core.database import get_session
from app.models.models import Incident, IncidentStatus, User
from app.schemas.schemas import IncidentCreate, IncidentRead, IncidentStatusUpdate

router = APIRouter(prefix="/api/incidents", tags=["incidents"])


@router.get("", response_model=list[IncidentRead])
def list_incidents(
    status_filter: IncidentStatus | None = Query(default=None, alias="status"),
    _: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> list[Incident]:
    stmt = select(Incident).order_by(Incident.updated_at.desc())
    if status_filter is not None:
        stmt = stmt.where(Incident.status == status_filter)
    return list(session.exec(stmt).all())


@router.get("/{incident_id}", response_model=IncidentRead)
def get_incident(
    incident_id: int,
    _: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> Incident:
    incident = session.get(Incident, incident_id)
    if not incident:
        raise HTTPException(status_code=404, detail="Ocorrencia nao encontrada.")
    return incident


@router.post("", response_model=IncidentRead, status_code=201)
def create_incident(
    payload: IncidentCreate,
    _: User = Depends(require_civil_defense),
    session: Session = Depends(get_session),
) -> Incident:
    incident = Incident(**payload.model_dump())
    session.add(incident)
    session.commit()
    session.refresh(incident)
    return incident


@router.patch("/{incident_id}/status", response_model=IncidentRead)
def update_status(
    incident_id: int,
    payload: IncidentStatusUpdate,
    _: User = Depends(require_civil_defense),
    session: Session = Depends(get_session),
) -> Incident:
    incident = session.get(Incident, incident_id)
    if not incident:
        raise HTTPException(status_code=404, detail="Ocorrencia nao encontrada.")
    incident.status = payload.status
    if payload.notes is not None:
        incident.notes = payload.notes
    incident.updated_at = datetime.now(timezone.utc)
    session.add(incident)
    session.commit()
    session.refresh(incident)
    return incident
