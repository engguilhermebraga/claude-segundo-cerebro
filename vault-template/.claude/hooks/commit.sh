#!/usr/bin/env bash
# Commit + push automático do vault ao fim de cada resposta do Claude.
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

LOG=".claude/hooks/git.log"

git add -A
git diff --cached --quiet && exit 0   # nada mudou

git commit -q -m "cérebro: $(date '+%Y-%m-%d %H:%M')" >>"$LOG" 2>&1

# Só faz push se houver remote configurado
if git remote | grep -q .; then
  git push -q >>"$LOG" 2>&1 || echo "$(date '+%F %T') push falhou" >>"$LOG"
fi
exit 0
