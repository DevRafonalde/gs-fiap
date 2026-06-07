# 🛰️ Sentinela — Monitoramento de queimadas via satélite

> **Olhos de satélite contra o fogo.** Da órbita à ação, em minutos.

Solução desenvolvida para a **Global Solution FIAP — Space Connect** (Tecnologia Espacial aplicada ao Monitoramento Ambiental e Climático). O Sentinela transforma dados de satélite da NASA em **alertas acionáveis de queimadas**, conectando **satélite + cidadão + defesa civil** em um único ciclo de resposta.

![Flutter](https://img.shields.io/badge/App-Flutter-02569B?logo=flutter)
![FastAPI](https://img.shields.io/badge/API-FastAPI-009688?logo=fastapi)
![NASA FIRMS](https://img.shields.io/badge/Dados-NASA%20FIRMS-E03C31)
![i18n](https://img.shields.io/badge/Idiomas-PT%20%7C%20EN%20%7C%20ES%20%7C%20FR-555)

---

## O problema

Queimadas destroem biomas, emitem gases de efeito estufa e ameaçam comunidades. Os satélites **já detectam** os focos em quase tempo real — mas esse dado raramente chega de forma **acionável** a quem precisa agir. Falta também a **verdade de campo**: o satélite mostra *onde* há calor, não confirma *o que* acontece no solo.

## A solução

Uma plataforma **híbrida (mobile + web)** que fecha o ciclo:

- **Satélite** → focos de calor da NASA FIRMS, classificados por severidade (FRP + confiança).
- **Cidadão** → recebe alertas de proximidade e **reporta** fogo/fumaça (crowdsourcing georreferenciado).
- **Defesa Civil** → **valida** reportes, abre **ocorrências** e gerencia o **despacho** até o controle.

Cada foco é enriquecido com **vento (propagação)**, **risco de fogo**, **qualidade do ar** e **pontos de apoio** próximos — tudo de fontes públicas e gratuitas.

## Funcionalidades

- 🗺️ **Mapa** de focos com camadas de satélite (NASA GIBS), filtros por severidade e marcador crítico pulsante.
- 🏠 **Início** com índice de risco do dia, KPIs, alerta de proximidade e eventos globais.
- 🔔 **Alertas** (focos ativos) + **Evacuação** (abrigos/hospitais/bombeiros e eventos NASA EONET).
- 📷 **Reporte colaborativo** (cidadão) e **moderação + despacho** (defesa civil) com gestos de swipe.
- 📊 Painel com histórico/replay; detalhe do foco com **rota** e qualidade do ar.
- 🌗 **Tema claro/escuro**, **4 idiomas (PT/EN/ES/FR)** e **acessibilidade** (escala de texto, modo daltônico).
- 🛡️ Autenticação **JWT** por papel; gamificação para engajar contribuidores.

## Arquitetura

![Arquitetura](docs/diagramas/arquitetura.png)

```
App Flutter (mobile + web)  ──HTTP + JWT──►  Backend FastAPI  ──►  Banco (SQLite/Postgres)
  Clean Architecture                          (auth, reports,            │
  Provider · flutter_map · fl_chart            incidents, areas,         └─ proxy ─► APIs públicas
                                               stats, proxy FIRMS)           (NASA FIRMS/EONET/GIBS,
                                                                              Open-Meteo, OpenStreetMap)
```

Processo principal em **BPMN**: `docs/diagramas/bpmn_processo_principal.png`.

## Tecnologias

| Camada | Stack |
|---|---|
| App | Flutter/Dart, Material 3, google_fonts, flutter_map (OSM), fl_chart, lucide_icons_flutter, provider |
| Backend | FastAPI, SQLModel, Uvicorn, JWT (python-jose), bcrypt, httpx |
| Dados | NASA FIRMS, NASA EONET, NASA GIBS, Open-Meteo, OpenStreetMap (Nominatim/Overpass) |
| Infra | Docker, OpenAPI/Swagger, Pytest |

## Como executar

### 1) Backend (`sentinela-api/`)
```bash
cd sentinela-api
python -m venv .venv && source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env        # opcional: cole sua FIRMS_MAP_KEY gratuita
uvicorn app.main:app --reload
```
Docs interativas: **http://localhost:8000/docs**. Sem `MAP_KEY`, o backend usa o **CSV público real** da NASA; com a chave, usa a **API oficial** com filtro por área.

### 2) App (`sentinela/`)
```bash
cd sentinela
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
# Android emulador: use --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Usuários de demonstração: `cidadao@sentinela.app` · `defesa@sentinela.app` — senha `sentinela123`.

> Cadastro público cria sempre **cidadão**; contas de **Defesa Civil** são provisionadas
> (seed/admin) e usadas apenas no login — o backend nunca aceita o papel vindo do cliente.

## Qualidade e testes

```bash
# Backend (FastAPI): lint + testes
cd sentinela-api
ruff check app
pytest -q            # fluxos de auth/moderação, segurança e regras de fogo

# App (Flutter): análise estática + testes
cd sentinela
flutter analyze
flutter test         # unit (FireProvider, FireUtils) + widget
```

A **CI** (GitHub Actions, `.github/workflows/ci.yml`) roda `ruff`, `pytest`, `flutter analyze`
e `flutter test` a cada push/PR — falhas **quebram o build** (sem `|| true`).

## Estrutura

```
.
├── sentinela/          # App Flutter (mobile + web)
├── sentinela-api/      # Backend FastAPI
├── docs/               # Relatório técnico, BPMN, mockups, roteiros dos vídeos
└── README.md
```

## Entregáveis da Global Solution

- 🎬 Vídeo Pitch (YouTube, não listado): **[INSERIR LINK]**
- 🎬 Vídeo Técnico (YouTube, não listado): **[INSERIR LINK]**
- 📄 Relatório Técnico: `docs/Relatorio_Tecnico_Sentinela.pdf`
- 💻 Código-fonte: este repositório

## Fontes de dados

NASA FIRMS (LANCE/EOSDIS) · NASA EONET · NASA GIBS/Worldview · Open-Meteo · OpenStreetMap · International Charter "Space and Major Disasters". Uso conforme os termos de cada provedor.

---

Projeto acadêmico — FIAP, turma 3SIOA, 2026.
