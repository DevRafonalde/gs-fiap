from fastapi import APIRouter, Depends, HTTPException, Query
from sqlmodel import Session, select

from app.api.deps import get_current_user, require_civil_defense
from app.core.database import get_session
from app.models.models import (
    Incident,
    IncidentSource,
    Report,
    ReportStatus,
    User,
)
from app.schemas.schemas import ReportCreate, ReportModerate, ReportRead

router = APIRouter(prefix="/api/reports", tags=["reports"])


@router.post("", response_model=ReportRead, status_code=201)
def create_report(
    payload: ReportCreate,
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> Report:
    report = Report(
        user_id=current_user.id,
        latitude=payload.latitude,
        longitude=payload.longitude,
        type=payload.type,
        description=payload.description,
        photo_url=payload.photo_url,
    )
    session.add(report)
    session.commit()
    session.refresh(report)
    return report


@router.get("", response_model=list[ReportRead])
def list_reports(
    status_filter: ReportStatus | None = Query(default=None, alias="status"),
    _: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> list[Report]:
    stmt = select(Report).order_by(Report.created_at.desc())
    if status_filter is not None:
        stmt = stmt.where(Report.status == status_filter)
    return list(session.exec(stmt).all())


@router.get("/mine", response_model=list[ReportRead])
def my_reports(
    current_user: User = Depends(get_current_user),
    session: Session = Depends(get_session),
) -> list[Report]:
    stmt = (
        select(Report)
        .where(Report.user_id == current_user.id)
        .order_by(Report.created_at.desc())
    )
    return list(session.exec(stmt).all())


@router.post("/{report_id}/moderate", response_model=ReportRead)
def moderate_report(
    report_id: int,
    payload: ReportModerate,
    agent: User = Depends(require_civil_defense),
    session: Session = Depends(get_session),
) -> Report:
    """Defesa Civil valida ou recusa um reporte. Ao validar, premia o
    cidadao (gamificacao) e abre uma ocorrencia a partir do reporte.
    """
    report = session.get(Report, report_id)
    if not report:
        raise HTTPException(status_code=404, detail="Reporte nao encontrado.")
    if payload.status not in (ReportStatus.validated, ReportStatus.rejected):
        raise HTTPException(status_code=400, detail="Status de moderacao invalido.")
    if report.status != ReportStatus.pending:
        raise HTTPException(
            status_code=409,
            detail="Reporte ja foi moderado anteriormente.",
        )

    report.status = payload.status
    session.add(report)

    if payload.status == ReportStatus.validated:
        reporter = session.get(User, report.user_id)
        if reporter:
            reporter.points += 10
            session.add(reporter)
        incident = Incident(
            title=f"Reporte validado - {report.type.value}",
            latitude=report.latitude,
            longitude=report.longitude,
            severity="moderada",
            source=IncidentSource.citizen_report,
            report_id=report.id,
            notes=report.description,
        )
        session.add(incident)

    session.commit()
    session.refresh(report)
    return report
