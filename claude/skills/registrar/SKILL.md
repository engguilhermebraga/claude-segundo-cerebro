---
name: registrar
description: Registra no segundo cérebro (Obsidian) o que foi feito na sessão do projeto atual. Atualiza a nota do projeto, marca as tarefas concluídas, escreve o handoff (onde parei, o que falhou, o que ficou aberto), anota na Daily de hoje e envia o vault ao GitHub. Use quando o usuário terminar uma tarefa ou pedir para registrar ou anotar o progresso.
argument-hint: "[observação opcional]"
allowed-tools: Read Edit Write Grep Glob Bash(git -C *) Bash(git log *) Bash(git status *) Bash(git diff *) Bash(git branch *) Bash(git rev-parse *) Bash(date *)
---

# Registrar a sessão no segundo cérebro

Responda sempre em português do Brasil.

- **Vault:** `__VAULT__` (abaixo, `VAULT`)
- **Projeto:** nome da pasta raiz do repositório atual (`basename "$(git rev-parse --show-toplevel)"`), abaixo `NOME`
- **Hoje:** `date +%F`
- **Observação do usuário:** $ARGUMENTS

## 1. Levantar o que foi feito
Use a conversa desta sessão e o git do projeto: `git status`, `git log --oneline -15`,
`git diff --stat`, branch atual e PR aberto, se houver. Não invente: registre só o que aconteceu.

## 2. Atualizar `VAULT/Projetos/NOME.md`
Se a nota não existir, crie a partir de `VAULT/Templates/Projeto.md`, trocando `{{title}}`
e `{{date:YYYY-MM-DD}}` e preenchendo `pasta:` com o caminho do projeto.

- **Tarefas:** marque `- [x]` só nas concluídas com evidência (commit, teste passando, PR mergeado).
  Não apague tarefas. Acrescente como `- [ ]` as novas tarefas que surgiram.
- **Status atual:** reescreva em 1 a 3 linhas.
- **Decisões:** acrescente `- AAAA-MM-DD — decisão (motivo)` para cada decisão tomada.
- **Handoff:** crie ou substitua a seção `## Handoff` (logo antes de `## Decisões`) por:
  ```
  ## Handoff
  _Atualizado em AAAA-MM-DD HH:MM_
  - **Onde parei:**
  - **O que funcionou:**
  - **O que falhou / tentativas descartadas:**
  - **Em aberto:**
  - **Próximo passo:**
  - **Branch / PR:**
  ```
- Atualize `atualizado:` no frontmatter.

## 3. Atualizar `VAULT/Daily/HOJE.md`
Se não existir, crie a partir de `VAULT/Templates/Daily.md`, trocando as variáveis `{{date:...}}`.
- Em **Registro**, acrescente 1 a 3 tópicos curtos com `[[NOME]]`.
- Em **Projetos tocados**, inclua `[[NOME]]` se ainda não estiver lá.
- Marque `- [x]` nas prioridades do dia que esta sessão concluiu.

## 4. Enviar o vault ao GitHub
```
git -C "VAULT" add -A
git -C "VAULT" commit -m "registro: NOME HOJE"
git -C "VAULT" push
```
Se não houver mudanças ou o push falhar, apenas avise.

## 5. Responder
Resumo em até 6 linhas: tarefas marcadas, tarefas novas, próximo passo e se o envio deu certo.

## Regras
- Não altere o código do projeto nesta skill; só o vault.
- Nunca registre senhas, tokens ou chaves.
- Seja conciso: notas curtas e objetivas.
