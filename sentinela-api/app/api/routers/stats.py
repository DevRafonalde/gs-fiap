from fastapi import APIRouter, Depends, Query
from sqlmodel import Session, func, select

from app.api.deps import get_current_user
from app.core.database import get_session
from app.models.models import (
    Incident,
    IncidentStatus,
    Report,
    ReportStatus,
    User,
)
from app.schemas.schemas import SeverityBreakdown, StatsRead
from app.services import firms_service

router = APIRouter(prefix="/api/stats", tags=["stats"])

DEFAULT_AREA = "-74,-34,-34,6"


@router.get("", response_model=StatsRead)
async def get_stats(
    area: str = Query(default=DEFAULT_AREA),
    day_range: int = Query(default=2, ge=1, le=10),
    _: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> StatsRead:
    hotspots = await firms_service.get_hotspots(area=area, day_range=day_range)

    breakdown = SeverityBreakdown()
    total_frp = 0.0
    critical = 0
    for h in hotspots:
        sev = h.get("severity", "baixa")
        setattr(breakdown, sev, getattr(breakdown, sev, 0) + 1)
        total_frp += float(h.get("frp", 0) or 0)
        if sev == "critica":
            critical += 1

    reports_pending = session.exec(
        select(func.count()).select_from(Report).where(
            Report.status == ReportStatus.pending,
        ),
    ).one()
    incidents_open = session.exec(
        select(func.count()).select_from(Incident).where(
            Incident.status != IncidentStatus.controlled,
        ),
    ).one()

    return StatsRead(
        total_fires=len(hotspots),
        critical_fires=critical,
        total_frp=round(total_frp, 1),
        by_severity=breakdown,
        reports_pending=int(reports_pending),
        incidents_open=int(incidents_open),
    )
