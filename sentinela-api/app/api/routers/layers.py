from datetime import date, timedelta

from fastapi import APIRouter, Query

router = APIRouter(prefix="/api/layers", tags=["layers"])

GIBS = "https://gibs.earthdata.nasa.gov/wmts/epsg3857/best"


@router.get("")
def list_layers(layer_date: str | None = Query(default=None, alias="date")) -> dict:
    """Camadas de satelite da NASA GIBS prontas para o flutter_map (WMTS REST).

    Os placeholders {z}/{y}/{x} sao preenchidos pelo cliente de mapa.
    GIBS publica os dados de "ontem" como mais estavel.
    """
    d = layer_date or (date.today() - timedelta(days=1)).isoformat()

    def url(layer: str, matrix: str, ext: str) -> str:
        return f"{GIBS}/{layer}/default/{d}/{matrix}/{{z}}/{{y}}/{{x}}.{ext}"

    return {
        "date": d,
        "layers": [
            {
                "id": "true_color",
                "name": "Cor real (MODIS Terra)",
                "url": url(
                    "MODIS_Terra_CorrectedReflectance_TrueColor",
                    "GoogleMapsCompatible_Level9",
                    "jpg",
                ),
                "max_zoom": 9,
            },
            {
                "id": "thermal",
                "name": "Anomalias termicas (VIIRS)",
                "url": url(
                    "VIIRS_SNPP_Thermal_Anomalies_375m_All",
                    "GoogleMapsCompatible_Level8",
                    "png",
                ),
                "max_zoom": 8,
            },
            {
                "id": "aerosol",
                "name": "Aerossol / fumaca (MODIS)",
                "url": url(
                    "MODIS_Terra_Aerosol",
                    "GoogleMapsCompatible_Level6",
                    "png",
                ),
                "max_zoom": 6,
            },
        ],
    }
