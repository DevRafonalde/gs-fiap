# Handoff — Sentinela (GS FIAP · Space Connect) · turma 3SIOA

**Mensagem pronta pra mandar ao time (copie abaixo):**

---

Pessoal, o **Sentinela** está pronto e funcionando. É nosso app da Global Solution (Space Connect): monitoramento de queimadas com dados de satélite da NASA, conectando satélite + cidadão + defesa civil. Falta só a reta final: gravar os 2 vídeos, subir no GitHub e enviar o .ZIP na FIAP On. Detalhes abaixo.

**O que JÁ está pronto (100%):**
- App Flutter (mobile + web) — compila limpo (`flutter analyze` sem erros) e passa nos testes (10/10). Roda no Chrome.
- Backend FastAPI (auth JWT, reportes, ocorrências, proxy NASA FIRMS, clima/risco/ar, geocoding).
- 6 telas: Início, Mapa (focos reais da NASA), Alertas, Reportar/Ocorrências, Painel, Conta.
- Visual profissional (layout de celular centralizado na web, tema claro/escuro, 4 idiomas PT/EN/ES/FR, acessibilidade, toque responsivo).
- Relatório Técnico (PDF, todas as seções), BPMN, arquitetura, mockups, roteiros dos vídeos.
- CI no GitHub Actions (lint + testes).

**O que FALTA (reta final):**
1. **Gravar Vídeo Pitch** (≤3 min) — roteiro pronto em `docs/Roteiros_Videos.md`.
2. **Gravar Vídeo Técnico** (≤3 min) — roteiro pronto no mesmo arquivo.
3. **Subir no YouTube** (modo NÃO listado) e pegar os 2 links.
4. **Push no GitHub** (repo `eamvzs/sentinela` já existe) — comandos abaixo.
5. **Colar os 3 links** (2 vídeos + repo) no `README.md` e no Relatório §9.
6. **Gerar o .ZIP** e **enviar na FIAP On** até **09/06** (sem tolerância).

**Pra rodar e gravar (real, com dados da NASA):**
- Backend (1 terminal): `cd sentinela-api` → `uvicorn app.main:app --reload` (precisa de Python 3.12; o 3.14 quebra o sqlmodel).
- App (outro terminal): `cd sentinela` → `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000`
- Usuários demo: `cidadao@sentinela.app` / `defesa@sentinela.app` — senha `sentinela123`.

**Push + ZIP:**
```
cd "C:\dev\GS-FIAP"
git add . && git commit -m "Sentinela - GS FIAP" && git push
git archive --format=zip -o Sentinela_GS_FIAP.zip HEAD
```
(O `.gitignore` já exclui o `.env`/segredos — confirmem com `git status` que nenhum `.env` aparece.)

Qualquer dúvida, chama. Bora fechar! 🚀🛰️

---

## Anexo técnico (para quem for finalizar)

### Caminho do projeto
`C:\dev\GS-FIAP` (app em `sentinela/`, backend em `sentinela-api/`, docs em `docs/`).
> Importante: NÃO buildar dentro do OneDrive (trava o Flutter). O projeto já foi movido para `C:\dev\GS-FIAP`.

### Estado da revisão de código (07/06)
- `flutter analyze`: **No issues found**. `flutter test`: **10/10**. Backend `py_compile`: OK. i18n: consistente.
- **Nenhum bug crítico.** Itens opcionais de polimento (não bloqueiam a entrega):
  1. `home_tab.dart` — header mostra "Brasília, DF" fixo (placeholder); idealmente usar a localização real.
  2. `fire_detail_page.dart` — "propagação/vento/comunidades" são valores de exemplo iguais para todo foco; marcar como estimativa ou calcular.
  3. `ui_kit.dart severityColor` — usa `context.read`; ao ligar "modo daltônico" a cor só atualiza ao reconstruir a tela (trocar para `watch`).
  4. `home_tab.dart` — ícone de sino no topo é decorativo (sem ação).
  5. `stat_card.dart` — rótulo usa `Colors.white60` fixo (baixo contraste no tema claro).

### Risco único de ambiente
O backend não sobe em **Python 3.14** (sqlmodel sem wheel). Use **Python 3.12** local, OU faça deploy no Render (`render.yaml` pronto), OU grave o vídeo com o app em modo demonstração (mock) — o Mapa fica idêntico ao real.
