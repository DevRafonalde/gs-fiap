from fastapi import APIRouter, HTTPException, Query

from app.services import weather_service

router = APIRouter(prefix="/api", tags=["environment"])


@router.get("/weather")
async def weather(lat: float = Query(...), lon: float = Query(...)) -> dict:
    try:
        return await weather_service.get_weather(lat, lon)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha no clima: {exc}")


@router.get("/spread")
async def spread(
    lat: float = Query(...),
    lon: float = Query(...),
    frp: float = Query(default=20.0),
) -> dict:
    try:
        return await weather_service.get_spread(lat, lon, frp)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha na propagacao: {exc}")


@router.get("/air-quality")
async def air_quality(lat: float = Query(...), lon: float = Query(...)) -> dict:
    try:
        return await weather_service.get_air_quality(lat, lon)
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=502, detail=f"Falha na qualidade do ar: {exc}")
