---
name: entregar
description: Entrega o trabalho do branch atual por PR (GitHub Flow) — testes, commit convencional, push do branch, PR com Closes #N e acompanhamento do CI. Use quando o usuário pedir para entregar, subir ou abrir o PR. Nunca faz merge.
---

# Entregar por PR

Responda em português do Brasil. Siga a seção "Fluxo de Git e automação" de `docs/plano-fase-1.md`.

1. **Branch.** Se estiver na `main`, crie o branch `<tipo>/<nº da issue>-<assunto>` (ex.: `feat/12-doctor`).
   Sem número de issue claro na conversa, pergunte antes de criar.
2. **Testes.** Com `go.mod`: `go test ./...`. Sem: `bash tests/run-tests.sh`. Falhou → pare e mostre o erro.
3. **Commit.** Mostre `git status` e `git diff --stat`. Adicione só os arquivos da tarefa (nada de `.env`,
   chaves ou `settings.local.json`). Mensagem Conventional Commits em português (`feat:`, `fix:`, `docs:`,
   `ci:`, `refactor:`, `test:`, `chore:`).
4. **Push.** `git push -u origin <branch>`. Nunca na `main`, nunca com `--force`.
5. **PR.** Se o branch ainda não tem PR: `gh pr create` com título convencional e corpo curto
   (o que mudou, como testar) terminando em `Closes #N` quando houver issue. Se já tem, só o push basta.
6. **CI.** `gh pr checks --watch`. Informe o resultado e o link do PR. CI vermelho → mostre o job que falhou
   e proponha a correção.
7. **Nunca faça merge** sem o usuário pedir. Quando ele pedir: `gh pr merge --squash --delete-branch`,
   depois `git switch main && git pull`.
