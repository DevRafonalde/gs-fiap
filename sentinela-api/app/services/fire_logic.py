"""Regras de negocio puras sobre focos de calor, risco e propagacao.

Sem dependencia de framework para facilitar teste e reuso.
"""
from __future__ import annotations

import math


def normalize_confidence(raw: str | float) -> float:
    """Normaliza 'confidence' para 0..1.

    VIIRS usa l/n/h; MODIS usa 0..100.
    """
    if raw is None:
        return 0.5
    v = str(raw).strip().lower()
    mapping = {"l": 0.3, "low": 0.3, "n": 0.6, "nominal": 0.6, "h": 0.9, "high": 0.9}
    if v in mapping:
        return mapping[v]
    try:
        return max(0.0, min(1.0, float(v) / 100.0))
    except ValueError:
        return 0.5


def classify_severity(frp: float, confidence: str | float) -> str:
    """Classifica severidade combinando FRP (MW) e confianca."""
    conf = normalize_confidence(confidence)
    if frp >= 100 or (frp >= 50 and conf >= 0.8):
        return "critica"
    if frp >= 30:
        return "alta"
    if frp >= 10:
        return "moderada"
    return "baixa"


def haversine_km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    r = 6371.0
    d_lat = math.radians(lat2 - lat1)
    d_lon = math.radians(lon2 - lon1)
    a = (
        math.sin(d_lat / 2) ** 2
        + math.cos(math.radians(lat1))
        * math.cos(math.radians(lat2))
        * math.sin(d_lon / 2) ** 2
    )
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


def fire_risk_index(
    temperature_c: float,
    humidity_pct: float,
    wind_kmh: float,
    precipitation_mm: float = 0.0,
) -> dict:
    """Indice de risco de fogo 0..100 (heuristico, inspirado em fatores do FWI).

    Quanto mais quente, seco e ventoso (e menos chuva), maior o risco.
    Nao substitui modelos oficiais (INPE/FWI); e um indicador operacional.
    """
    temp_factor = max(0.0, min(1.0, (temperature_c - 10) / 30))      # 10C..40C
    dry_factor = max(0.0, min(1.0, (100 - humidity_pct) / 80))        # quanto mais seco
    wind_factor = max(0.0, min(1.0, wind_kmh / 50))                   # 0..50 km/h
    rain_factor = max(0.0, 1 - min(1.0, precipitation_mm / 10))       # chuva reduz risco

    score = (
        0.30 * temp_factor
        + 0.35 * dry_factor
        + 0.20 * wind_factor
        + 0.15 * rain_factor
    ) * 100
    score = round(score, 1)

    if score >= 75:
        level = "muito_alto"
    elif score >= 55:
        level = "alto"
    elif score >= 35:
        level = "medio"
    else:
        level = "baixo"

    return {"score": score, "level": level}


def spread_forecast(
    frp: float,
    wind_kmh: float,
    wind_direction_deg: float,
    humidity_pct: float,
) -> dict:
    """Estimativa simplificada de propagacao do fogo.

    Calcula uma taxa de avanco (ROS, km/h) na direcao do vento, escalada
    por intensidade (FRP) e secura do ar. Retorna projecoes para 1/3/6 h.
    Modelo heuristico para visualizacao; nao e previsao operacional.
    """
    dryness = max(0.2, (100 - humidity_pct) / 100)
    intensity = min(1.5, 0.4 + frp / 120)
    base_ros = (wind_kmh / 10.0) * dryness * intensity  # km/h
    base_ros = round(base_ros, 2)

    # O fogo avanca na direcao para onde o vento sopra.
    bearing = (wind_direction_deg + 180) % 360

    def project(hours: float) -> dict:
        dist = round(base_ros * hours, 2)
        return {"hours": hours, "distance_km": dist}

    return {
        "rate_of_spread_kmh": base_ros,
        "bearing_deg": round(bearing, 1),
        "projections": [project(1), project(3), project(6)],
    }
