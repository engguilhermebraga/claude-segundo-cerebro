#!/usr/bin/env bash
# Hook commit-msg (lefthook): exige Conventional Commits no título.
# Uso: commit-msg.sh <arquivo da mensagem>
set -euo pipefail

# Título = primeira linha que não é comentário (#) nem vazia.
titulo="$(grep -v '^#' "$1" | grep -m1 -v '^[[:space:]]*$' || true)"

# Mensagens geradas pelo próprio Git passam.
case "$titulo" in
  "Merge "* | "Revert "* | "fixup! "* | "squash! "* | "amend! "*) exit 0 ;;
esac

if ! printf '%s' "$titulo" | grep -Eq '^(feat|fix|docs|ci|refactor|test|chore)(\([a-z0-9-]+\))?!?: [^[:space:]].*'; then
  {
    echo "Mensagem fora do padrão Conventional Commits: \"$titulo\""
    echo "Use <tipo>[(escopo)]: <descrição>, com tipo feat, fix, docs, ci, refactor, test ou chore."
    echo "Ex.: feat: comando doctor com 11 verificações"
  } >&2
  exit 1
fi
