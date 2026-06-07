import logging

import httpx
from fastapi import APIRouter, HTTPException, Query

from app.core.cache import TTLCache

logger = logging.getLogger("sentinela")
router = APIRouter(prefix="/api/events", tags=["events"])

EONET_URL = "https://eonet.gsfc.nasa.gov/api/v3/events"
_events_cache: TTLCache[dict] = TTLCache(ttl_seconds=600)


@router.get("")
async def list_events(
    category: str = Query(default="wildfires"),
    limit: int = Query(default=30, ge=1, le=100),
    status: str = Query(default="open"),
) -> dict:
    """Eventos naturais (NASA EONET). Conecta o app ao contexto global de
    desastres monitorados por satelite (alinhado ao International Charter).
    """
    cache_key = f"{category}|{limit}|{status}"
    cached = _events_cache.get(cache_key)
    if cached is not None:
        return cached

    params = {"category": category, "limit": limit, "status": status}
    try:
        async with httpx.AsyncClient(timeout=15) as client:
            resp = await client.get(EONET_URL, params=params)
            resp.raise_for_status()
            raw = resp.json()
    except Exception as exc:  # noqa: BLE001
        logger.warning("Falha ao obter eventos EONET: %s", exc)
        raise HTTPException(status_code=502, detail=f"Falha ao obter eventos: {exc}")

    events = []
    for ev in raw.get("events", []):
        geoms = ev.get("geometry", [])
        last = geoms[-1] if geoms else None
        coords = last.get("coordinates") if last else None
        events.append(
            {
                "id": ev.get("id"),
                "title": ev.get("title"),
                "date": last.get("date") if last else None,
                "longitude": coords[0] if coords else None,
                "latitude": coords[1] if coords else None,
                "link": ev.get("link"),
            },
        )
    result = {"category": category, "count": len(events), "events": events}
    _events_cache.set(cache_key, result)
    return result
