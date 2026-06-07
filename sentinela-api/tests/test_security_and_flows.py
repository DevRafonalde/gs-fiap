"""Testes de seguranca e dos fluxos de negocio principais.

Cobrem, sem depender de rede externa (FIRMS em modo demonstracao):
- cadastro publico NAO concede papel de Defesa Civil (anti escalada de privilegio);
- moderacao de reporte gera ocorrencia e premia o cidadao (gamificacao);
- /api/stats exige autenticacao e devolve o formato esperado;
- seed e idempotente.
"""
import os
import uuid

os.environ.setdefault("DATABASE_URL", "sqlite:///./test_sentinela.db")
os.environ.setdefault("FIRMS_MAP_KEY", "")  # modo demonstracao

from fastapi.testclient import TestClient  # noqa: E402
from sqlmodel import Session, select  # noqa: E402

from app.core.database import create_db_and_tables, engine  # noqa: E402
from app.core.security import hash_password  # noqa: E402
from app.main import app  # noqa: E402
from app.models.models import Role, User  # noqa: E402

create_db_and_tables()
client = TestClient(app)


def _unique_email(prefix: str = "u") -> str:
    # Dominio real: email-validator rejeita TLDs reservados como .test.
    return f"{prefix}_{uuid.uuid4().hex[:10]}@sentinela.app"


def _register_citizen() -> tuple[str, str]:
    email, pwd = _unique_email("cit"), "x123456"
    r = client.post(
        "/api/auth/register",
        json={"name": "Cidadao Teste", "email": email, "password": pwd},
    )
    assert r.status_code == 201, r.text
    return email, pwd


def _make_civil_defense() -> tuple[str, str]:
    """Cria um agente de Defesa Civil direto no banco (papel provisionado)."""
    email, pwd = _unique_email("agente"), "defesa123"
    with Session(engine) as session:
        session.add(
            User(
                name="Agente Teste",
                email=email,
                hashed_password=hash_password(pwd),
                role=Role.civil_defense,
            ),
        )
        session.commit()
    return email, pwd


def _token(email: str, password: str) -> str:
    resp = client.post(
        "/api/auth/login", data={"username": email, "password": password},
    )
    assert resp.status_code == 200, resp.text
    return resp.json()["access_token"]


def _auth(token: str) -> dict:
    return {"Authorization": f"Bearer {token}"}


def test_public_register_cannot_become_civil_defense():
    # Mesmo enviando role=civil_defense, o backend cria SEMPRE cidadao.
    email, pwd = _unique_email("hack"), "x123456"
    r = client.post(
        "/api/auth/register",
        json={
            "name": "Tentativa",
            "email": email,
            "password": pwd,
            "role": "civil_defense",
        },
    )
    assert r.status_code == 201, r.text
    assert r.json()["user"]["role"] == "citizen"

    # E, sendo cidadao, nao pode moderar (403).
    token = _token(email, pwd)
    forbidden = client.post(
        "/api/reports/1/moderate", json={"status": "validated"}, headers=_auth(token),
    )
    assert forbidden.status_code == 403


def test_register_rejects_short_password():
    r = client.post(
        "/api/auth/register",
        json={"name": "X", "email": _unique_email(), "password": "123"},
    )
    assert r.status_code == 422  # validacao do schema (min 6)


def test_moderation_creates_incident_and_awards_points():
    cemail, cpwd = _register_citizen()
    ctoken = _token(cemail, cpwd)
    points_before = client.get("/api/auth/me", headers=_auth(ctoken)).json()["points"]

    rep = client.post(
        "/api/reports",
        json={"latitude": -15.0, "longitude": -47.0, "type": "fire"},
        headers=_auth(ctoken),
    )
    assert rep.status_code == 201
    rid = rep.json()["id"]

    aemail, apwd = _make_civil_defense()
    atoken = _token(aemail, apwd)

    mod = client.post(
        f"/api/reports/{rid}/moderate",
        json={"status": "validated"},
        headers=_auth(atoken),
    )
    assert mod.status_code == 200
    assert mod.json()["status"] == "validated"

    # Moderar de novo o mesmo reporte -> conflito.
    mod2 = client.post(
        f"/api/reports/{rid}/moderate",
        json={"status": "validated"},
        headers=_auth(atoken),
    )
    assert mod2.status_code == 409

    # Uma ocorrencia foi aberta a partir do reporte validado.
    incidents = client.get("/api/incidents", headers=_auth(atoken)).json()
    assert any(i.get("report_id") == rid for i in incidents)

    # O cidadao foi premiado (+10 pontos).
    points_after = client.get("/api/auth/me", headers=_auth(ctoken)).json()["points"]
    assert points_after == points_before + 10


def test_stats_requires_auth_and_returns_shape():
    assert client.get("/api/stats").status_code in (401, 403)

    aemail, apwd = _make_civil_defense()
    token = _token(aemail, apwd)
    r = client.get("/api/stats", headers=_auth(token))
    assert r.status_code == 200
    body = r.json()
    for key in (
        "total_fires",
        "critical_fires",
        "total_frp",
        "by_severity",
        "reports_pending",
        "incidents_open",
    ):
        assert key in body
    assert body["total_fires"] >= 0


def test_seed_is_idempotent():
    from app.seed import seed

    seed()
    seed()
    with Session(engine) as session:
        cidadaos = session.exec(
            select(User).where(User.email == "cidadao@sentinela.app"),
        ).all()
    assert len(cidadaos) <= 1
