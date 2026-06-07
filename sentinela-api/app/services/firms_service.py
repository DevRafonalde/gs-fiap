"""Proxy da NASA FIRMS (API Area, CSV). Esconde a MAP_KEY do cliente e
adiciona cache simples em memoria. Em modo demonstracao, gera dados
simulados realistas para o Brasil.
"""
from __future__ import annotations

import logging
import random
import time
from datetime import datetime, timedelta, timezone

import httpx

from app.core.config import settings
from app.services.fire_logic import classify_severity, normalize_confidence

logger = logging.getLogger("sentinela")

FIRMS_BASE = "https://firms.modaps.eosdis.nasa.gov/api/area/csv"
DEFAULT_SOURCE = "VIIRS_SNPP_NRT"

# CSV publico de focos ativos (sem chave) - VIIRS Suomi-NPP, America do Sul, 24h.
# Usado como fonte REAL quando nao ha MAP_KEY configurada.
PUBLIC_CSV_URL = (
    "https://firms.modaps.eosdis.nasa.gov/data/active_fire/"
    "suomi-npp-viirs-c2/csv/SUOMI_VIIRS_C2_South_America_24h.csv"
)
_PUBLIC_CACHE: dict[str, tuple[float, list[dict]]] = {}
_MAX_HOTSPOTS = 1500  # limita para manter o app fluido

# Fonte efetiva do ultimo fetch: "firms_api" (chave), "realtime_public"
# (CSV publico real) ou "simulated" (fallback offline).
STATE: dict[str, str] = {"source": "unknown"}

# Cache simples: chave -> (timestamp, dados). TTL para respeitar limites da API.
_CACHE: dict[str, tuple[float, list[dict]]] = {}
_CACHE_TTL_SECONDS = 600  # 10 min


def _parse_csv(csv_text: str) -> list[dict]:
    lines = [ln for ln in csv_text.splitlines() if ln.strip()]
    if len(lines) < 2:
        return []
    header = [h.strip() for h in lines[0].split(",")]
    idx = {name: i for i, name in enumerate(header)}

    lat_i = idx.get("latitude")
    lon_i = idx.get("longitude")
    bright_i = idx.get("bright_ti4", idx.get("brightness"))
    conf_i = idx.get("confidence")
    frp_i = idx.get("frp")
    date_i = idx.get("acq_date")
    time_i = idx.get("acq_time")
    sat_i = idx.get("satellite")
    dn_i = idx.get("daynight")

    if lat_i is None or lon_i is None:
        return []

    out: list[dict] = []
    for line in lines[1:]:
        cols = line.split(",")
        if len(cols) <= lon_i:
            continue
        try:
            lat = float(cols[lat_i])
            lon = float(cols[lon_i])
        except (ValueError, IndexError):
            continue
        frp = _safe_float(cols, frp_i)
        conf_raw = cols[conf_i].strip() if conf_i is not None and conf_i < len(cols) else "n"
        out.append(
            {
                "latitude": lat,
                "longitude": lon,
                "brightness": _safe_float(cols, bright_i),
                "frp": frp,
                "confidence": round(normalize_confidence(conf_raw), 2),
                "severity": classify_severity(frp, conf_raw),
                "acquired_at": _parse_dt(cols, date_i, time_i),
                "satellite": cols[sat_i].strip() if sat_i is not None and sat_i < len(cols) else "-",
                "day_night": cols[dn_i].strip() if dn_i is not None and dn_i < len(cols) else "D",
            },
        )
    return out


def _safe_float(cols: list[str], i: int | None) -> float:
    if i is None or i >= len(cols):
        return 0.0
    try:
        return float(cols[i])
    except ValueError:
        return 0.0


def _parse_dt(cols: list[str], date_i: int | None, time_i: int | None) -> str:
    try:
        date = cols[date_i].strip() if date_i is not None else ""
        t = cols[time_i].strip() if time_i is not None else "0"
        y, m, d = (int(x) for x in date.split("-"))
        tt = int(t) if t.isdigit() else 0
        return datetime(y, m, d, tt // 100, tt % 100, tzinfo=timezone.utc).isoformat()
    except (ValueError, AttributeError, IndexError):
        return datetime.now(timezone.utc).isoformat()


def _mock_fires(seed: int = 42) -> list[dict]:
    rnd = random.Random(seed)
    now = datetime.now(timezone.utc)
    clusters = [
        (-5.5, -60.0), (-9.0, -56.0), (-15.6, -47.8),
        (-12.6, -55.7), (-18.0, -56.6), (-3.1, -50.5),
    ]
    out: list[dict] = []
    for clat, clon in clusters:
        for _ in range(rnd.randint(8, 17)):
            base = rnd.random()
            frp = (
                rnd.random() * 15 if base < 0.6
                else 15 + rnd.random() * 40 if base < 0.9
                else 60 + rnd.random() * 90
            )
            frp = round(frp, 1)
            conf = "l" if rnd.random() < 0.25 else ("n" if rnd.random() < 0.7 else "h")
            out.append(
                {
                    "latitude": round(clat + (rnd.random() - 0.5) * 2.2, 4),
                    "longitude": round(clon + (rnd.random() - 0.5) * 2.2, 4),
                    "brightness": round(300 + rnd.random() * 70, 1),
                    "frp": frp,
                    "confidence": round(normalize_confidence(conf), 2),
                    "severity": classify_severity(frp, conf),
                    "acquired_at": (now - timedelta(minutes=rnd.randint(0, 1440))).isoformat(),
                    "satellite": "N",
                    "day_night": "D" if rnd.random() > 0.5 else "N",
                },
            )
    return out


def _filter_bbox(hotspots: list[dict], area: str) -> list[dict]:
    """Filtra focos pela bounding box 'oeste,sul,leste,norte'."""
    try:
        w, s, e, n = (float(x) for x in area.split(","))
    except (ValueError, AttributeError):
        return hotspots
    return [
        h
        for h in hotspots
        if s <= h["latitude"] <= n and w <= h["longitude"] <= e
    ]


async def _fetch_public(area: str) -> list[dict]:
    """Foco REAL via CSV publico da NASA (sem chave), filtrado pela area."""
    now = time.time()
    cached = _PUBLIC_CACHE.get("sa")
    if cached and now - cached[0] < _CACHE_TTL_SECONDS:
        data = cached[1]
    else:
        async with httpx.AsyncClient(timeout=25) as client:
            resp = await client.get(PUBLIC_CSV_URL, follow_redirects=True)
            resp.raise_for_status()
            data = _parse_csv(resp.text)
        _PUBLIC_CACHE["sa"] = (now, data)
    out = _filter_bbox(data, area) if area != "world" else data
    out.sort(key=lambda h: h.get("frp", 0), reverse=True)
    return out[:_MAX_HOTSPOTS]


async def get_hotspots(area: str, day_range: int, source: str = DEFAULT_SOURCE) -> list[dict]:
    """Retorna focos de calor para uma area (oeste,sul,leste,norte) e janela."""
    if settings.firms_demo_mode:
        # Sem MAP_KEY: tenta o CSV publico (dados REAIS); se falhar, simula.
        try:
            data = await _fetch_public(area)
            STATE["source"] = "realtime_public"
            return data
        except Exception as exc:  # noqa: BLE001
            logger.warning(
                "CSV publico da NASA indisponivel (%s); usando dados simulados.",
                exc,
            )
            STATE["source"] = "simulated"
            return _mock_fires()

    cache_key = f"{source}/{area}/{day_range}"
    now = time.time()
    cached = _CACHE.get(cache_key)
    if cached and now - cached[0] < _CACHE_TTL_SECONDS:
        return cached[1]

    url = f"{FIRMS_BASE}/{settings.firms_map_key}/{source}/{area}/{day_range}"
    async with httpx.AsyncClient(timeout=20) as client:
        resp = await client.get(url)
        resp.raise_for_status()
        text = resp.text
        if "Invalid" in text or text.lower().startswith("error"):
            raise ValueError(f"Resposta invalida da NASA FIRMS: {text[:120]}")
        data = _parse_csv(text)

    # Prioriza os focos mais intensos e limita o volume (mesmo criterio do
    # caminho publico) para manter o payload leve e o app fluido.
    data.sort(key=lambda h: h.get("frp", 0), reverse=True)
    data = data[:_MAX_HOTSPOTS]

    _CACHE[cache_key] = (now, data)
    STATE["source"] = "firms_api"
    return data
