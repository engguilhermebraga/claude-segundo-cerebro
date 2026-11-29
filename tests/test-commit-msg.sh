#!/usr/bin/env bash
# Testes do scripts/git-hooks/commit-msg.sh (Conventional Commits, hook commit-msg do lefthook).
# Uso: bash tests/test-commit-msg.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT/scripts/git-hooks/commit-msg.sh"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

PASS=0; FAIL=0
espera() {  # espera "aceita|recusa" "mensagem"
  local quer="$1" msg="$2" obtido=aceita
  printf '%s\n' "$msg" > "$T/MSG"
  bash "$SCRIPT" "$T/MSG" >/dev/null 2>&1 || obtido=recusa
  local titulo="${msg%%$'\n'*}"
  if [ "$obtido" = "$quer" ]; then PASS=$((PASS+1)); printf '  \033[32m✓\033[0m %s: %s\n' "$quer" "$titulo"
  else FAIL=$((FAIL+1)); printf '  \033[31m✗\033[0m deveria %s: %s\n' "$quer" "$titulo"; fi
}

echo "== commit-msg.sh"
espera aceita "feat: comando doctor com 11 verificações"
espera aceita "fix(recall): hook sem vault não quebra"
espera aceita "ci: matriz com macOS"
espera aceita "docs: README"
espera aceita "refactor: extrai gitx"
espera aceita "test: casos do doctor"
espera aceita "chore: preparar o Claude"
espera aceita "feat!: troca o formato da config"
espera aceita "$(printf 'fix: x\n\ncorpo explicando\n\nCloses #3')"
espera aceita "# comentário do git
feat: título depois de comentário"
espera aceita "Merge branch 'main' into feat/12-doctor"
espera aceita "Revert \"feat: x\""
espera aceita "fixup! feat: x"
espera recusa "adiciona doctor"
espera recusa "Feat: maiúscula"
espera recusa "feat:sem espaço"
espera recusa "feat: "
espera recusa "feature: tipo inválido"
espera recusa "feat(Escopo Errado): x"
espera recusa ""

echo
echo "Resultado: $PASS passaram, $FAIL falharam"
[ "$FAIL" -eq 0 ]
