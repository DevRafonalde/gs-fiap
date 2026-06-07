# Como publicar no GitHub (PowerShell) — repo eamvzs/sentinela

O repositório **https://github.com/eamvzs/sentinela** já existe (com um commit inicial).
Falta enviar o código. Faça na **PowerShell**, dentro da pasta do projeto.

## Pré-requisito (uma vez)
- Ter o **Git** instalado: https://git-scm.com/download/win
- No 1º push, o Git abre uma janela para você **logar no GitHub** (navegador) ou pede um
  **Personal Access Token** no lugar da senha. Não use a senha da conta — use o login pelo
  navegador (Git Credential Manager) ou um token (github.com → Settings → Developer settings
  → Personal access tokens).

## Passo a passo (copie e cole)

```powershell
# 1) Entre na pasta do projeto
cd "C:\Users\eduardo.vasques\OneDrive - Serena\Documentos\Global Solution FIAP 1 - Semestre 2026"

# 2) Inicialize o git e faça o primeiro commit
git init
git add .
git commit -m "Sentinela - Global Solution FIAP (Space Connect)"
git branch -M main

# 3) Aponte para o repositório remoto
git remote add origin https://github.com/eamvzs/sentinela.git

# 4) Envie (o remoto tem só um README de criacao; sobrescrevemos com --force)
git push -u origin main --force
```

> O `--force` é seguro aqui porque o único conteúdo no remoto é o commit inicial automático.
> Se preferir preservar esse README inicial, troque o passo 4 por:
> `git pull origin main --allow-unrelated-histories` (resolva conflitos) e depois `git push -u origin main`.

## Confirme que NÃO subiu segredo
O `.gitignore` já ignora o `.env` (sua MAP_KEY) e o `.venv`/`build`. Confira:
```powershell
git status            # nenhum .env deve aparecer
git ls-files | Select-String ".env"   # nao deve retornar sentinela-api/.env
```

## Depois do push
1. Abra https://github.com/eamvzs/sentinela e confira se `sentinela/`, `sentinela-api/`, `docs/` e o `README.md` apareceram.
2. A aba **Actions** mostrará a CI rodando (ruff/pytest/flutter).
3. Cole o link do repositório e os 2 links dos vídeos no `README.md` (seção "Entregáveis")
   e no Relatório Técnico (§9).

## Gerar o .ZIP para a FIAP On (opcional, após o commit)
```powershell
git archive --format=zip -o Sentinela_GS_FIAP.zip HEAD
```
