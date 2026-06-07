# Roteiros dos vídeos — Sentinela (GS FIAP · Space Connect)

Dois vídeos, cada um com **até 3 minutos**, publicados no **YouTube em modo não listado**. Os links entram no Relatório Técnico.

Dicas gerais de gravação:
- Grave a tela do app rodando **no navegador** (`flutter run -d chrome`) — é mais estável para captura. Tenha o **backend rodando** antes (`uvicorn app.main:app --reload`).
- Use os usuários de demonstração: `cidadao@sentinela.app` e `defesa@sentinela.app` (senha `sentinela123`).
- Fale em ritmo natural; ~150 palavras por minuto. Cada roteiro abaixo já está dimensionado para caber em 3 min.

---

## Vídeo 1 — Pitch (comercial)

Objetivo: vender a solução como produto real (impacto, inovação, viabilidade).

| Tempo | Narração (fala) | O que mostrar na tela |
|------|------------------|------------------------|
| 0:00–0:15 | "Todo ano, queimadas destroem biomas inteiros no Brasil. Os satélites já enxergam o fogo nascendo — o problema é que esse dado quase nunca chega, a tempo, a quem precisa agir." | Imagens de queimada / mapa do Brasil com focos acendendo (tela do app: Mapa). |
| 0:15–0:45 | "Apresentamos o Sentinela: uma plataforma que transforma dados de satélite da NASA em alertas acionáveis de queimadas, conectando satélite, cidadão e defesa civil em um único ciclo de resposta." | Logo/abertura + tela do Mapa com focos coloridos por intensidade. |
| 0:45–1:25 | "O satélite mostra onde o fogo está. O cidadão confirma o que acontece no chão, enviando um reporte com foto e GPS. E a defesa civil age: valida o reporte, abre a ocorrência e despacha a equipe — tudo em tempo real." | Alternar: detalhe do foco → tela Reportar (cidadão) → tela Ocorrências/Despacho (defesa civil). |
| 1:25–2:05 | "Cada foco vem enriquecido com inteligência: severidade pela potência do fogo, vento para prever a propagação, qualidade do ar e comunidades em risco no entorno. Não é só um ponto no mapa — é uma decisão pronta." | Detalhe do foco mostrando FRP, vento, qualidade do ar, comunidades próximas. |
| 2:05–2:40 | "E o melhor: roda com dados 100% gratuitos da NASA, Open-Meteo e OpenStreetMap. Custo de dados zero, pronto para defesa civil, prefeituras e produtores rurais. Impacto ambiental real, com viabilidade imediata." | Painel com KPIs + histórico (replay); destacar 'dados abertos'. |
| 2:40–3:00 | "Sentinela: olhos de satélite contra o fogo. Da órbita à ação, em minutos." | Logo final + tagline + (opcional) link/contato. |

---

## Vídeo 2 — Apresentação técnica

Objetivo: arquitetura, tecnologias, funcionalidades e demonstração funcional.

| Tempo | Narração (fala) | O que mostrar na tela |
|------|------------------|------------------------|
| 0:00–0:20 | "O Sentinela é uma solução híbrida: um app Flutter que roda em mobile e web, um backend em FastAPI e um conjunto de APIs públicas de satélite e clima. Vou mostrar a arquitetura e o sistema funcionando." | Diagrama de arquitetura (docs/diagramas/arquitetura.png). |
| 0:20–0:50 | "O app segue Clean Architecture — apresentação, domínio e dados — com estado em Provider e mapa via flutter_map. O backend, em FastAPI com SQLModel, centraliza autenticação JWT, regras de negócio e as integrações, escondendo a chave da NASA." | Diagrama + estrutura de pastas do projeto (VS Code). |
| 0:50–1:40 | "Na prática: faço login como cidadão e reporto um foco com GPS. Agora entro como defesa civil, valido esse reporte — e ele vira automaticamente uma ocorrência, premiando o cidadão. No despacho, avanço o status até 'controlada'." | Demo: login cidadão → Reportar → logout → login defesa → aba Moderação (validar) → aba Despacho (avançar status). |
| 1:40–2:10 | "No mapa, alterno camadas de satélite da NASA GIBS e filtro por severidade. O painel traz indicadores e o replay temporal dos últimos dias. Tudo isso vindo do backend." | Mapa: botão de camadas + filtros; Painel: KPIs + slider de replay. |
| 2:10–2:45 | "O backend expõe documentação automática em /docs. Aqui estão os endpoints de focos (proxy da NASA FIRMS com cache), reportes, ocorrências, clima e risco. A camada de segurança usa JWT e bcrypt, e o projeto tem testes automatizados — todos verdes." | Navegador em http://localhost:8000/docs (Swagger) + terminal com `pytest` passando. |
| 2:45–3:00 | "Resiliência por design: sem backend ou sem chave, o app cai em modo demonstração. Código completo no GitHub. Obrigado!" | App em modo demonstração + tela final com link do repositório. |

---

## Checklist antes de gravar

- [ ] Backend rodando (`uvicorn app.main:app --reload`) e acessível em `/docs`.
- [ ] App rodando (`flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000`).
- [ ] Usuários de demonstração criados (seed automático na 1ª execução do backend).
- [ ] Resolução de captura limpa (esconder notificações).
- [ ] Subir no YouTube como **não listado** e colar os links no Relatório Técnico.
