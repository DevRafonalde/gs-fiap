from collections import Counter

from fastapi import APIRouter, HTTPException, Query

from app.services import firms_service

router = APIRouter(prefix="/api/fires", tags=["fires"])

DEFAULT_AREA = "-74,-34,-34,6"  # Brasil (oeste,sul,leste,norte)


@router.get("")
async def get_fires(
    area: str = Query(default=DEFAULT_AREA),
    day_range: int = Query(default=2, ge=1, le=10),
) -> dict:
    """Focos de calor (proxy NASA FIRMS). A MAP_KEY fica no servidor."""
    try:
        hotspots = await firms_service.get_hotspots(area=area, day_range=day_range)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha ao obter focos: {exc}")
    source = firms_service.STATE.get("source", "unknown")
    return {
        "area": area,
        "day_range": day_range,
        "source": source,  # firms_api | realtime_public | simulated
        "demo_mode": source == "simulated",
        "count": len(hotspots),
        "hotspots": hotspots,
    }


@router.get("/timeseries")
async def get_timeseries(
    area: str = Query(default=DEFAULT_AREA),
    day_range: int = Query(default=7, ge=1, le=10),
) -> dict:
    """Serie temporal de focos por dia (para historico e replay)."""
    try:
        hotspots = await firms_service.get_hotspots(area=area, day_range=day_range)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha ao obter focos: {exc}")

    buckets: Counter[str] = Counter()
    for h in hotspots:
        day = str(h.get("acquired_at", ""))[:10]
        if day:
            buckets[day] += 1
    series = [{"date": d, "count": c} for d, c in sorted(buckets.items())]
    return {"area": area, "series": series}
