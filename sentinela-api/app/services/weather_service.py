"""Integracao com Open-Meteo (gratuito, sem chave):
- Forecast API: vento, umidade, temperatura, precipitacao -> risco e propagacao.
- Air Quality API: PM2.5, PM10 e indice US AQI -> impacto da fumaca na saude.
"""
from __future__ import annotations

import httpx

from app.core.cache import TTLCache
from app.services.fire_logic import fire_risk_index, spread_forecast

FORECAST_URL = "https://api.open-meteo.com/v1/forecast"
AIR_URL = "https://air-quality-api.open-meteo.com/v1/air-quality"

# Caches por coordenada arredondada (~100 m). Clima muda devagar; arejar a
# qualidade do ar um pouco mais. Reduz chamadas repetidas a Open-Meteo.
_weather_cache: TTLCache[dict] = TTLCache(ttl_seconds=300)
_air_cache: TTLCache[dict] = TTLCache(ttl_seconds=600)


def _coord_key(lat: float, lon: float) -> str:
    return f"{round(lat, 3)},{round(lon, 3)}"


async def get_weather(lat: float, lon: float) -> dict:
    cache_key = _coord_key(lat, lon)
    cached = _weather_cache.get(cache_key)
    if cached is not None:
        return cached

    params = {
        "latitude": lat,
        "longitude": lon,
        "current": "temperature_2m,relative_humidity_2m,wind_speed_10m,"
        "wind_direction_10m,precipitation",
        "timezone": "auto",
    }
    async with httpx.AsyncClient(timeout=15) as client:
        resp = await client.get(FORECAST_URL, params=params)
        resp.raise_for_status()
        cur = resp.json().get("current", {})

    temp = float(cur.get("temperature_2m", 25))
    humidity = float(cur.get("relative_humidity_2m", 50))
    wind = float(cur.get("wind_speed_10m", 10))
    wind_dir = float(cur.get("wind_direction_10m", 0))
    precip = float(cur.get("precipitation", 0))

    risk = fire_risk_index(temp, humidity, wind, precip)
    result = {
        "temperature_c": temp,
        "humidity_pct": humidity,
        "wind_kmh": wind,
        "wind_direction_deg": wind_dir,
        "precipitation_mm": precip,
        "fire_risk": risk,
    }
    _weather_cache.set(cache_key, result)
    return result


async def get_spread(lat: float, lon: float, frp: float) -> dict:
    """Combina clima atual com a intensidade do foco para projetar avanco."""
    weather = await get_weather(lat, lon)
    spread = spread_forecast(
        frp=frp,
        wind_kmh=weather["wind_kmh"],
        wind_direction_deg=weather["wind_direction_deg"],
        humidity_pct=weather["humidity_pct"],
    )
    return {"weather": weather, "spread": spread}


def _aqi_category(aqi: float) -> str:
    if aqi <= 50:
        return "boa"
    if aqi <= 100:
        return "moderada"
    if aqi <= 150:
        return "ruim_grupos_sensiveis"
    if aqi <= 200:
        return "ruim"
    if aqi <= 300:
        return "muito_ruim"
    return "perigosa"


async def get_air_quality(lat: float, lon: float) -> dict:
    cache_key = _coord_key(lat, lon)
    cached = _air_cache.get(cache_key)
    if cached is not None:
        return cached

    params = {
        "latitude": lat,
        "longitude": lon,
        "current": "pm2_5,pm10,us_aqi",
        "timezone": "auto",
    }
    async with httpx.AsyncClient(timeout=15) as client:
        resp = await client.get(AIR_URL, params=params)
        resp.raise_for_status()
        cur = resp.json().get("current", {})

    aqi = float(cur.get("us_aqi", 0) or 0)
    result = {
        "pm2_5": cur.get("pm2_5"),
        "pm10": cur.get("pm10"),
        "us_aqi": aqi,
        "category": _aqi_category(aqi),
    }
    _air_cache.set(cache_key, result)
    return result
