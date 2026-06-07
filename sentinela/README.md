# Sentinela — App (Flutter)

Aplicativo híbrido (Android, iOS e Web) do **Sentinela**, de monitoramento de queimadas via satélite. Consome o backend `sentinela-api`.

## Stack

Flutter/Dart · Material 3 (tema claro/escuro) · `google_fonts` (Plus Jakarta Sans) · `flutter_map` (OpenStreetMap) · `fl_chart` · `lucide_icons` · `provider` · `flutter_localizations` (PT/EN/ES/FR).

## Arquitetura (Clean Architecture)

```
lib/
├── core/            # config, tema (Material 3), constantes, utils
├── l10n/            # internacionalizacao (PT/EN/ES/FR)
├── data/            # datasources (API/FIRMS), models, repositorios
├── domain/          # entidades e contratos (FireRepository, ...)
└── presentation/    # paginas, providers (estado) e design system (widgets)
```

Inversão de dependência: a UI depende de abstrações (`FireRepository`), não de implementações — permite trocar a fonte de focos (backend, FIRMS direto ou mock) sem alterar telas.

## Como executar

```bash
flutter pub get

# Web (recomendado para gravar a demo)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

# Android (emulador)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

> Suba o backend antes: `cd ../sentinela-api && uvicorn app.main:app --reload`.

Parâmetros via `--dart-define`:
- `API_BASE_URL` — base do backend (padrão `http://localhost:8000`).

## Funcionalidades

Início (risco do dia, KPIs, proximidade) · Mapa (camadas de satélite, filtros, propagação) · Alertas + Evacuação · Reporte colaborativo · Ocorrências/despacho (defesa civil) · Detalhe do foco (rota, qualidade do ar) · Conta (tema, idioma, acessibilidade).

## Idiomas

Português, Inglês, Espanhol e Francês — troca em **Conta › Idioma**, com persistência.

## Usuários de demonstração

`cidadao@sentinela.app` · `defesa@sentinela.app` — senha `sentinela123`.
