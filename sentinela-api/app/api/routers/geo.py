from fastapi import APIRouter, HTTPException, Query

from app.services import geo_service

router = APIRouter(prefix="/api/geo", tags=["geo"])


@router.get("/search")
async def search(q: str = Query(..., min_length=2)) -> dict:
    try:
        results = await geo_service.geocode(q)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha no geocoding: {exc}")
    return {"query": q, "results": results}


@router.get("/facilities")
async def facilities(
    lat: float = Query(...),
    lon: float = Query(...),
    radius_m: int = Query(default=15000, ge=1000, le=50000),
) -> dict:
    """Abrigos, hospitais e bombeiros proximos (OpenStreetMap/Overpass)."""
    try:
        results = await geo_service.nearby_facilities(lat, lon, radius_m)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha ao buscar apoio: {exc}")
    return {"count": len(results), "facilities": results}
