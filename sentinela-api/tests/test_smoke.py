"""Testes de fumaca: cobrem o fluxo principal sem depender de rede externa
(o modo demonstracao da FIRMS gera dados locais)."""
import os

os.environ.setdefault("DATABASE_URL", "sqlite:///./test_sentinela.db")
os.environ.setdefault("FIRMS_MAP_KEY", "")  # modo demonstracao

from fastapi.testclient import TestClient  # noqa: E402

from app.core.database import create_db_and_tables  # noqa: E402
from app.main import app  # noqa: E402
from app.services.fire_logic import classify_severity, fire_risk_index  # noqa: E402

create_db_and_tables()
client = TestClient(app)


def test_health():
    assert client.get("/health").json()["status"] == "ok"


def test_classify_severity():
    assert classify_severity(120, "h") == "critica"
    assert classify_severity(40, "n") == "alta"
    assert classify_severity(15, "l") == "moderada"
    assert classify_severity(2, "l") == "baixa"


def test_fire_risk_index_bounds():
    r = fire_risk_index(40, 10, 50, 0)
    assert 0 <= r["score"] <= 100
    assert r["level"] in {"baixo", "medio", "alto", "muito_alto"}


def test_fires_source():
    resp = client.get("/api/fires")
    assert resp.status_code == 200
    body = resp.json()
    assert body["count"] > 0
    assert body["source"] in ("realtime_public", "simulated", "firms_api")
    assert "severity" in body["hotspots"][0]


def test_auth_and_report_flow():
    email = "teste_cidadao@sentinela.app"
    client.post("/api/auth/register", json={
        "name": "Teste", "email": email, "password": "x123456", "role": "citizen",
    })
    login = client.post("/api/auth/login", data={"username": email, "password": "x123456"})
    assert login.status_code == 200
    token = login.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    r = client.post("/api/reports", json={
        "latitude": -15.7, "longitude": -47.9, "type": "fire",
    }, headers=headers)
    assert r.status_code == 201

    rid = r.json()["id"]
    forbidden = client.post(
        f"/api/reports/{rid}/moderate", json={"status": "validated"}, headers=headers,
    )
    assert forbidden.status_code == 403
