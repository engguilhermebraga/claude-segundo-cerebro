#!/usr/bin/env bash
# Guarda de Git do Claude Code (camada 4 do docs/plano-fase-1.md).
# Uso: guarda-git.sh commit|push  — chamado pelo hook PreToolUse.
# Sair com código 2 bloqueia o comando; o stderr vira instrução para o Claude.
acao="${1:-}"
entrada="$(cat 2>/dev/null || true)"   # JSON do hook, com o comando em tool_input.command

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

if [ "$(git branch --show-current)" = "main" ]; then
  echo "Bloqueado: você está na main. Crie um branch: git switch -c <tipo>/<nº da issue>-<assunto> (ex.: feat/12-doctor)." >&2
  exit 2
fi

# Push explícito para a main a partir de outro branch (ex.: git push origin HEAD:main).
if [ "$acao" = "push" ] && printf '%s' "$entrada" | grep -Eq 'git push[^"]*[[:space:]:]main([[:space:]"]|$)'; then
  echo "Bloqueado: push para a main não é permitido. Envie o branch e abra um PR (/entregar)." >&2
  exit 2
fi

if [ "$acao" = "commit" ]; then
  # Go a partir do Épico 2; até lá, a suíte em Bash da v1.
  if [ -f go.mod ]; then
    if ! go test -short ./... >/dev/null 2>&1; then
      echo "Bloqueado: os testes falharam. Rode go test ./... e corrija antes do commit." >&2
      exit 2
    fi
  elif [ -f tests/run-tests.sh ]; then
    if ! bash tests/run-tests.sh >/dev/null 2>&1; then
      echo "Bloqueado: os testes falharam. Rode bash tests/run-tests.sh e corrija antes do commit." >&2
      exit 2
    fi
  fi
fi

exit 0
