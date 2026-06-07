# ✅ Checklist de entrega — Global Solution (Sentinela)

**Prazo: 09/06/2026** (sem tolerância de atraso). Entrega via **arquivo .ZIP** na plataforma FIAP On.

## 1. Antes de enviar

- [ ] Gravar **Vídeo Pitch** (≤ 3 min) e publicar no YouTube **não listado**.
- [ ] Gravar **Vídeo Técnico** (≤ 3 min) e publicar no YouTube **não listado**.
- [ ] Colar os **2 links do YouTube** no Relatório Técnico (seção 9) e no `README.md`.
- [ ] Colar o **link do repositório GitHub** no Relatório Técnico e no `README.md`.
- [ ] Conferir que o repositório está **público** (ou compartilhado com o tutor).
- [ ] Conferir que o **`.env` NÃO foi versionado** (contém a MAP_KEY/segredos).
- [ ] Rodar o app uma vez (`flutter run`) e o backend (`uvicorn`) para validar.

## 2. Roteiros dos vídeos

Prontos em `docs/Roteiros_Videos.md` (com marcação de tempo e o que mostrar na tela).

## 3. Publicar no GitHub

```bash
# na raiz do projeto (esta pasta)
git init
git add .
git commit -m "Sentinela - Global Solution FIAP (Space Connect)"
git branch -M main
git remote add origin https://github.com/SEU_USUARIO/sentinela.git
git push -u origin main
```

> O `.gitignore` da raiz já exclui `.env`, `build/`, `.venv/`, bancos e arquivos temporários.
> Confirme com `git status` que **nenhum `.env`** aparece para commit.

## 4. Gerar o .ZIP para a FIAP On

Forma recomendada (gera um zip limpo, só com o que está versionado — exclui `.env`, `build/`, `.venv/`):

```bash
git archive --format=zip -o Sentinela_GS_FIAP.zip HEAD
```

Alternativa no Windows (PowerShell), caso não use git archive — copie para uma pasta limpa antes de compactar para não incluir `build/`, `.venv/` e `.env`:

```powershell
# exemplo simples (revise para excluir .venv/build/.env manualmente)
Compress-Archive -Path .\sentinela, .\sentinela-api, .\docs, .\README.md -DestinationPath .\Sentinela_GS_FIAP.zip -Force
```

## 5. Conteúdo do ZIP (confira)

- [ ] `sentinela/` (app Flutter) — **sem** `build/` e `.dart_tool/`
- [ ] `sentinela-api/` (backend) — **sem** `.venv/`, `*.db` e **sem `.env`**
- [ ] `docs/Relatorio_Tecnico_Sentinela.pdf` (e `.docx`)
- [ ] `docs/diagramas/` (BPMN + arquitetura) e `docs/mockups/`
- [ ] `docs/Roteiros_Videos.md`
- [ ] `README.md` com os 3 links (pitch, técnico, GitHub)

## 6. Critérios de avaliação (cobertura)

| Critério | Onde está |
|---|---|
| Delimitação do problema e requisitos | Relatório §1–§3 |
| Criatividade e inovação | Satélite + cidadão + defesa civil; crowdsourcing |
| Qualidade da arquitetura | Relatório §4 + `docs/diagramas/arquitetura.png` |
| Modelagem BPMN | `docs/diagramas/bpmn_processo_principal.png` |
| Prototipação / UX | `docs/mockups/` + app (tema dual, i18n, acessibilidade) |
| Protótipo funcional (Flutter) | `sentinela/` + backend `sentinela-api/` |
| Integração economia espacial + ambiental | NASA FIRMS/EONET/GIBS + Open-Meteo |
| Vídeos técnico e comercial | Links no relatório |
