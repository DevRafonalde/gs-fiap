from fastapi import APIRouter, Depends, HTTPException
from sqlmodel import Session, select

from app.api.deps import get_current_user
from app.core.database import get_session
from app.models.models import MonitoredArea, User
from app.schemas.schemas import MonitoredAreaCreate, MonitoredAreaRead

router = APIRouter(prefix="/api/areas", tags=["areas"])


@router.get("", response_model=list[MonitoredAreaRead])
def list_areas(
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> list[MonitoredArea]:
    stmt = select(MonitoredArea).where(MonitoredArea.user_id == current_user.id)
    return list(session.exec(stmt).all())


@router.post("", response_model=MonitoredAreaRead, status_code=201)
def create_area(
    payload: MonitoredAreaCreate,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> MonitoredArea:
    area = MonitoredArea(user_id=current_user.id, **payload.model_dump())
    session.add(area)
    session.commit()
    session.refresh(area)
    return area


@router.delete("/{area_id}", status_code=204)
def delete_area(
    area_id: int,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> None:
    area = session.get(MonitoredArea, area_id)
    if not area or area.user_id != current_user.id:
        raise HTTPException(status_code=404, detail="Area nao encontrada.")
    session.delete(area)
    session.commit()
