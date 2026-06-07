"""Integracao com OpenStreetMap (gratuito):
- Nominatim: geocodificacao (busca de local por nome).
- Overpass: pontos de apoio proximos (abrigos, hospitais, bombeiros).
"""
from __future__ import annotations

import httpx

from app.core.cache import TTLCache

NOMINATIM_URL = "https://nominatim.openstreetmap.org/search"
OVERPASS_URL = "https://overpass-api.de/api/interpreter"
# Nominatim exige um User-Agent identificavel.
_HEADERS = {"User-Agent": "Sentinela/1.0 (FIAP Global Solution; contato@sentinela.app)"}

# Geocoding e pontos de apoio sao estaveis: cache longo evita reincidir nos
# servidores publicos do OSM (que pedem ~1 req/s e podem bloquear abusos).
_geocode_cache: TTLCache[list[dict]] = TTLCache(ttl_seconds=3600)
_facilities_cache: TTLCache[list[dict]] = TTLCache(ttl_seconds=1800)


async def geocode(query: str, limit: int = 5) -> list[dict]:
    cache_key = f"{query.strip().lower()}|{limit}"
    cached = _geocode_cache.get(cache_key)
    if cached is not None:
        return cached

    params = {"q": query, "format": "json", "limit": limit, "countrycodes": "br"}
    async with httpx.AsyncClient(timeout=15, headers=_HEADERS) as client:
        resp = await client.get(NOMINATIM_URL, params=params)
        resp.raise_for_status()
        data = resp.json()
    results = [
        {
            "name": item.get("display_name"),
            "latitude": float(item["lat"]),
            "longitude": float(item["lon"]),
        }
        for item in data
    ]
    _geocode_cache.set(cache_key, results)
    return results


async def nearby_facilities(lat: float, lon: float, radius_m: int = 15000) -> list[dict]:
    """Busca abrigos, hospitais e quarteis de bombeiros num raio (metros)."""
    cache_key = f"{round(lat, 3)},{round(lon, 3)}|{radius_m}"
    cached = _facilities_cache.get(cache_key)
    if cached is not None:
        return cached

    query = f"""
    [out:json][timeout:25];
    (
      node["amenity"="shelter"](around:{radius_m},{lat},{lon});
      node["amenity"="hospital"](around:{radius_m},{lat},{lon});
      node["amenity"="fire_station"](around:{radius_m},{lat},{lon});
    );
    out body 40;
    """
    async with httpx.AsyncClient(timeout=30, headers=_HEADERS) as client:
        resp = await client.post(OVERPASS_URL, data={"data": query})
        resp.raise_for_status()
        elements = resp.json().get("elements", [])

    type_label = {
        "shelter": "abrigo",
        "hospital": "hospital",
        "fire_station": "bombeiros",
    }
    out: list[dict] = []
    for el in elements:
        tags = el.get("tags", {})
        amenity = tags.get("amenity", "")
        out.append(
            {
                "name": tags.get("name", type_label.get(amenity, amenity)),
                "type": type_label.get(amenity, amenity),
                "latitude": el.get("lat"),
                "longitude": el.get("lon"),
            },
        )
    _facilities_cache.set(cache_key, out)
    return out
