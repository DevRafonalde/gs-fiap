# Sentinela API

Backend do **Sentinela** — plataforma de monitoramento de queimadas com dados de satélite. Parte da Global Solution FIAP "Space Connect".

API REST em **FastAPI + SQLModel + SQLite**, com autenticação **JWT**, papéis (cidadão / defesa civil) e integração com dados públicos de satélite e clima.

## O que a API faz

- **Proxy NASA FIRMS** — serve focos de calor (VIIRS/MODIS) sem expor a `MAP_KEY` ao cliente, com cache de 10 min. Sem chave, opera em **modo demonstração** (dados simulados).
- **Reportes colaborativos** — cidadãos enviam focos de campo; a defesa civil **valida/recusa** (moderação). Reporte validado vira **ocorrência** e premia o cidadão (gamificação).
- **Ocorrências / despacho** — defesa civil gerencia status (em análise → em campo → controlada).
- **Áreas monitoradas (watchlist)** — usuário salva regiões com raio de alerta.
- **Clima e risco (Open-Meteo)** — vento, umidade e temperatura → índice de risco de fogo e **previsão de propagação**.
- **Qualidade do ar (Open-Meteo Air Quality)** — PM2.5 / US AQI próximo aos focos.
- **Eventos naturais (NASA EONET)** — feed global de incêndios (contexto do International Charter).
- **Geo (OpenStreetMap)** — busca de local (Nominatim) e abrigos/hospitais/bombeiros próximos (Overpass).
- **Camadas de satélite (NASA GIBS)** — URLs WMTS de cor real, anomalias térmicas e aerossol/fumaça.
- **Estatísticas** — agregados de focos + filas de reportes/ocorrências.

## Stack

| Camada | Tecnologia |
|---|---|
| Framework | FastAPI |
| ORM / modelos | SQLModel (SQLAlchemy + Pydantic) |
| Banco | SQLite (dev) / Postgres (prod) |
| Auth | JWT (python-jose) + bcrypt (passlib) |
| HTTP externo | httpx |
| Docs | OpenAPI / Swagger automático em `/docs` |

## Como rodar

### Opção A — Python local

```bash
cd sentinela-api
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env             # ajuste se quiser dados reais da FIRMS
uvicorn app.main:app --reload
```

Acesse a documentação interativa em **http://localhost:8000/docs**.

### Opção B — Docker

```bash
cd sentinela-api
docker compose up --build
```

## Variáveis de ambiente

Veja `.env.example`. A principal é `FIRMS_MAP_KEY` (gratuita em
https://firms.modaps.eosdis.nasa.gov/api/map_key/). Sem ela, a API entrega
dados simulados — útil para desenvolvimento e demonstração.

## Usuários de demonstração (seed automático)

| Papel | E-mail | Senha |
|---|---|---|
| Cidadão | `cidadao@sentinela.app` | `sentinela123` |
| Defesa Civil | `defesa@sentinela.app` | `sentinela123` |

## Principais endpoints

| Método | Rota | Descrição |
|---|---|---|
| POST | `/api/auth/register` | Cadastro |
| POST | `/api/auth/login` | Login (retorna JWT) |
| GET | `/api/fires` | Focos de calor (proxy FIRMS) |
| GET | `/api/fires/timeseries` | Série temporal (histórico/replay) |
| POST | `/api/reports` | Cidadão cria reporte |
| POST | `/api/reports/{id}/moderate` | Defesa civil valida/recusa |
| GET/POST/PATCH | `/api/incidents` | Ocorrências e despacho |
| GET/POST/DELETE | `/api/areas` | Áreas monitoradas |
| GET | `/api/weather` `/api/spread` `/api/air-quality` | Clima, propagação, ar |
| GET | `/api/events` | Eventos NASA EONET |
| GET | `/api/geo/search` `/api/geo/facilities` | Geocoding e abrigos |
| GET | `/api/layers` | Camadas de satélite GIBS |
| GET | `/api/stats` | Estatísticas agregadas |

## Testes

```bash
pip install pytest
pytest -q
```

## Fontes de dados

NASA FIRMS (LANCE/EOSDIS) · NASA EONET · NASA GIBS/Worldview · Open-Meteo · OpenStreetMap (Nominatim/Overpass). Uso conforme termos de cada provedor.
