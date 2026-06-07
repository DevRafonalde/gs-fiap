# Deploy do Sentinela API em nuvem (grátis)

Objetivo: publicar o backend numa URL pública para o app consumir (ótimo para a demo do vídeo). Duas opções gratuitas — **Render** (recomendado, usa o `render.yaml`) e **Railway**.

## Opção A — Render (recomendado)

1. Suba o projeto no GitHub (veja `docs/CHECKLIST_ENTREGA.md`).
2. Acesse https://render.com → **New** → **Blueprint** → conecte o repositório.
   - O Render detecta o `sentinela-api/render.yaml` e cria o serviço `sentinela-api`.
3. Em **Environment**, defina:
   - `FIRMS_MAP_KEY` = sua chave da NASA (opcional; sem ela usa o CSV público real).
   - `SECRET_KEY` = (o Render gera automaticamente via `generateValue`).
   - `CORS_ORIGINS` = `*` (ou a URL do app web).
4. **Create** → aguarde o build. A URL final será algo como
   `https://sentinela-api.onrender.com`.
5. Teste: abra `https://sentinela-api.onrender.com/docs` e `/health`.

> Plano free hiberna após inatividade; a 1ª requisição pode demorar ~30 s.

### Configuração manual (sem blueprint)
- Root Directory: `sentinela-api`
- Build: `pip install -r requirements.txt`
- Start: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- Runtime: Python 3.11 (`runtime.txt`)

## Opção B — Railway

1. https://railway.app → **New Project** → **Deploy from GitHub repo**.
2. Defina o **Root Directory** como `sentinela-api`.
3. Railway usa o `Procfile` (`uvicorn app.main:app --host 0.0.0.0 --port $PORT`).
4. Em **Variables**, adicione `FIRMS_MAP_KEY`, `SECRET_KEY`, `CORS_ORIGINS`.
5. Gere o domínio público em **Settings → Networking → Generate Domain**.

## Apontar o app para a API publicada

Rode o app Flutter com a URL pública:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://sentinela-api.onrender.com
```

## Observações de produção
- Banco: o SQLite some a cada redeploy (efêmero). Para persistir, troque `DATABASE_URL`
  por um Postgres (Render/Railway oferecem Postgres gerenciado) — o SQLModel é compatível.
- Nunca exponha `FIRMS_MAP_KEY`/`SECRET_KEY` no código; use sempre variáveis de ambiente.
- Restrinja `CORS_ORIGINS` ao domínio do app em produção.
