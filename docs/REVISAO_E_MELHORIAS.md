# Revisão técnica e melhorias — Sentinela

> Rodada de profissionalização do app (revisão completa do que já existia, correção de
> bugs/riscos e endurecimento de qualidade), antes de docs/diagramas e da publicação em prod.
> Data: 2026-06-05.

## Diagnóstico

O projeto **já estava maduro**: Clean Architecture nos dois lados, design system real (Material 3,
tokens), i18n PT/EN/ES/FR (~120 chaves), JWT + RBAC, fallback gracioso e integrações reais
(NASA FIRMS/EONET/GIBS, Open-Meteo, OpenStreetMap). As mudanças abaixo elevam segurança,
robustez, qualidade/testes, performance e UX — sem reescrever nada.

## Mudanças aplicadas

### Segurança & robustez
- **Escalada de privilégio corrigida (crítico):** `POST /api/auth/register` aceitava `role`
  arbitrária — qualquer um virava Defesa Civil. Agora o cadastro público cria **sempre cidadão**;
  o backend ignora o papel enviado pelo cliente. UI de cadastro ajustada (sem seletor de perfil).
  `sentinela-api/app/api/routers/auth.py`, `app/schemas/schemas.py`,
  `sentinela/lib/presentation/pages/login_page.dart`, `.../data/datasources/sentinela_api.dart`.
- **Validação de cadastro:** senha mínima de 6 e nome obrigatório no schema (`schemas.py`).
- **Cache TTL + cortesia nas APIs externas** (evita throttle/ban — Nominatim/Overpass pedem ~1 req/s):
  novo `app/core/cache.py` (TTLCache) usado em `weather_service` (clima 300s / ar 600s),
  `geo_service` (geocode 1h / facilities 30min) e router `events` (10min).
- **Logging estruturado** no lugar de `except` silencioso (fallback FIRMS, eventos).
- **Resiliência a cold start** (Render free hiberna ~30s): timeout do `ApiClient` 25s→45s e
  1 retry idempotente em GET/login (`sentinela/lib/data/datasources/api_client.dart`).

### Qualidade & testes
- **CI "com dentes"** (`.github/workflows/ci.yml`): removido `|| true` de `ruff`/`flutter analyze`;
  adicionado `flutter test`. Falhas passam a quebrar o build.
- **Backend — novos testes** (`tests/test_security_and_flows.py`): bloqueio de escalada de perfil,
  fluxo moderação→ocorrência+pontos, conflito de dupla moderação, `/api/stats`, seed idempotente.
  → **10/10 testes passando** (5 smoke + 5 novos).
- **Flutter — primeiros testes** (`sentinela/test/`): `FireUtils` (classify/haversine/confiança),
  `FireProvider` (estatísticas, filtro, demo-mode, nearestTo/countWithin) e widget `SeverityChip`.

### Performance
- **Clustering no mapa** (`map_page.dart`): o backend chegava a devolver **2622** focos e o mapa
  desenhava todos (cada crítico animado) → travava no web. Agora agrupa por grade conforme o zoom
  (cluster com contagem; toque dá zoom-in); só foco individual em zoom alto. API validada via context7.
- **Cap no payload de focos:** a rota com chave não limitava o volume; alinhado ao caminho público —
  ordena por FRP e limita a 1500 (`firms_service.get_hotspots`). Menos JSON, app mais fluido.

### UX & limpeza
- **"Modo demo" honesto:** antes vinha de uma dart-define de FIRMS (vestigial); agora reflete o
  `source` real do backend (`firms_api`/`realtime_public` = real; `simulated` = demo). Propagado por
  `fire_repository.dart` (interface), os dois repositórios, `sentinela_api.dart` e `fire_provider.dart`.
- **Estado vazio** na aba Despacho de Ocorrências (faltava); chave i18n `no_incidents` (4 idiomas).
- **Código morto removido:** método `_badge` não usado em `map_page.dart`.
- `setDayRange` alinhado ao backend (1–10).

## Validação executada (neste ambiente)
- **Backend:** `pytest` → **10/10**.
- **Dados REAIS da NASA** (com a `FIRMS_MAP_KEY` do `.env`): `source=firms_api`, **1500 focos**
  (após cap), severidade calculada, sem modo demo. A chave funciona.

## Decisões para o dono do projeto
1. **`dashboard_page.dart` (Painel/replay):** está **órfã** (não está na navegação), mas o README e o
   roteiro do vídeo técnico **vendem** esse recurso. Decida: (a) **religar** na navegação/menu
   (precisa de um ajuste de tema, pois usa cores fixas de tema escuro), ou (b) **remover** do app e
   tirar a menção dos entregáveis. Não mexi para não plugar UI não testada.
2. **`settings_page.dart`:** legada e órfã (substituída por `account_page` + `settings_controller`).
   Pode apagar — não consegui deletar aqui (ver Limitações). Sugestão: `git rm` após o commit inicial.
3. **Rotacionar a `SECRET_KEY`** do deploy (no Render use o `generateValue`); a `FIRMS_MAP_KEY` só
   como variável de ambiente no painel. Ambas estão no `.env` (fora do git) — mantenha assim.

## Pendências de ambiente (handoff — rode na sua máquina de dev)

> Esta máquina (OneDrive corporativo) **bloqueia o shell de escrever na pasta do projeto**, então
> `git init/add/commit` e `git archive` falham aqui, e `gh`/Flutter não estão instalados. As edições
> de código foram feitas; falta versionar/publicar/empacotar e rodar a verificação do Flutter.

```bash
# 0) Na máquina com Flutter, verifique o app (a parte que não pude rodar aqui):
cd sentinela && flutter pub get && flutter analyze && flutter test && cd ..

# 1) (opcional) remover páginas órfãs após decidir o item 1/2 acima:
#   git rm sentinela/lib/presentation/pages/settings_page.dart

# 2) Versionar e publicar (repo público):
git init -b main
git add .
git status            # CONFIRA: nenhum .env / *.db / .venv aparece
git commit -m "Sentinela - Global Solution FIAP (Space Connect)"
gh repo create sentinela --public --source=. --push   # ou crie no site e: git remote add origin <url> && git push -u origin main

# 3) Deploy do backend (Render) — usa o render.yaml:
#   New > Blueprint > conecte o repo > defina FIRMS_MAP_KEY no painel > Create.
#   Valide: https://<seu-servico>.onrender.com/health  e  /api/fires

# 4) ZIP limpo para a FIAP On:
git archive --format=zip -o Sentinela_GS_FIAP.zip HEAD
```

Depois do push, a **CI** roda sozinha (`ruff`, `pytest`, `flutter analyze`, `flutter test`) e
confirma o lado Flutter que não pôde ser compilado aqui.
