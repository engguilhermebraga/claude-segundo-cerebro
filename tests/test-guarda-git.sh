#!/usr/bin/env bash
# Testes do .claude/hooks/guarda-git.sh (hook PreToolUse do Claude Code).
# Uso: bash tests/test-guarda-git.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOOK="$ROOT/.claude/hooks/guarda-git.sh"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT

# Repositório descartável (sem tests/run-tests.sh, então o commit não roda a suíte).
git init -q -b main "$T/repo"
git -C "$T/repo" -c user.email=t@t -c user.name=T commit -q --allow-empty -m "inicial"
export CLAUDE_PROJECT_DIR="$T/repo"
mkdir -p "$T/repo/sub"

# Outro repositório (como o vault), na main e com espaço no caminho, dentro de um HOME falso.
export HOME="$T/home"
OUTRO="$HOME/Área de trabalho/vault"
git init -q -b main "$OUTRO"
git init -q -b main "$HOME/simples"

PASS=0; FAIL=0
# roda "branch" "acao" "comando" ["cwd"] → imprime o código de saída do hook
roda() {
  git -C "$T/repo" switch -q -C "$1" 2>/dev/null
  jq -cn --arg c "$3" --arg d "${4:-$T/repo}" \
    '{tool_name:"Bash",cwd:$d,tool_input:{command:$c,description:"envia o branch, nunca a main"}}' \
    | "$HOOK" "$2" >/dev/null 2>&1
  echo $?
}
espera() {  # espera "descrição" código_esperado branch acao comando [cwd]
  local desc="$1" esperado="$2" obtido
  obtido="$(roda "$3" "$4" "$5" "${6:-}")"
  if [ "$obtido" = "$esperado" ]; then PASS=$((PASS+1)); printf '  \033[32m✓\033[0m %s\n' "$desc"
  else FAIL=$((FAIL+1)); printf '  \033[31m✗\033[0m %s (saída %s, esperado %s)\n' "$desc" "$obtido" "$esperado"; fi
}

echo "== guarda-git.sh"
espera "bloqueia commit na main"            2 main      commit 'git commit -m "x"'
espera "bloqueia push estando na main"      2 main      push   'git push'
espera "bloqueia push origin main"          2 feat/1-a  push   'git push origin main'
espera "bloqueia push HEAD:main"            2 feat/1-a  push   'git push origin HEAD:main'
espera "bloqueia push com refs/heads/main"  2 feat/1-a  push   'git push origin HEAD:refs/heads/main'
espera "bloqueia push main depois de &&"    2 feat/1-a  push   'git add . && git push -u origin main'
espera "libera push do branch"              0 feat/1-a  push   'git push -u origin feat/1-a'
espera "libera commit fora da main"         0 feat/1-a  commit 'git commit -m "x"'
espera "libera branch com main no nome"     0 feat/1-a  push   'git push origin feat/1-main-x'
espera "libera push com 'main' na mensagem do commit" 0 feat/1-a push \
  "git commit -m \"bloqueia push na main\" && git push -u origin feat/1-a"
espera "libera push com 'main' em texto após o push" 0 feat/1-a push \
  'git push -u origin feat/1-a && echo "a main está protegida"'
espera "libera push com heredoc citando main" 0 feat/1-a push \
  "$(printf 'git commit -F - <<EOF\nfix: git push na main\nEOF\ngit push -u origin feat/1-a')"
# Caso real que gerou a issue #3: heredoc com "git push" e, depois, "a main " seguido de espaço.
espera "libera push com heredoc do caso real (#3)" 0 feat/1-a push \
  "$(printf 'git commit -q -F - <<EOF\nchore: x\n\n- hooks para git commit e git push\n- bloqueia push para a\n  main a partir de outro branch\nEOF\ngit push -u origin feat/1-a 2>&1 | tail -3')"
espera "bloqueia git -C dir push origin main" 2 feat/1-a push 'git -C /tmp/x push origin main'

echo "== outro repositório (issue #46), com o projeto na main"
espera "libera git -C outro commit (caminho com espaço)" 0 main commit "git -C \"$OUTRO\" commit -m x"
espera "libera git -C outro push para a main dele"       0 main push   "git -C \"$OUTRO\" push origin main"
espera "libera cd outro && git commit"                   0 main commit "cd \"$OUTRO\" && git add -A && git commit -m x"
espera "libera caminho com \$HOME"                       0 main commit 'git -C "$HOME/Área de trabalho/vault" commit -m x'
espera "libera caminho com \${HOME}"                     0 main push   'git -C "${HOME}/Área de trabalho/vault" push'
espera "libera caminho com ~"                            0 main commit 'git -C ~/simples commit -m x'
espera "libera caminho com espaço escapado"              0 main commit 'git -C ~/Área\ de\ trabalho/vault commit -m x'
espera "libera git commit com o cwd no outro"            0 main commit 'git commit -m x' "$OUTRO"
espera "libera env e opções antes do -C"                 0 main commit "GIT_X=1 git -c user.name=T -C \"$OUTRO\" commit -m x"

echo "== comando sem commit/push de verdade (filtro do hook é de melhor esforço)"
espera "libera texto que só cita git commit"  0 main commit 'echo "depois rode git commit -m x"'
espera "libera script que só cita git push"   0 main push \
  "$(printf 'python3 - <<EOF\nprint("o sync faz o git push")\nEOF')"

echo "== continua bloqueando no próprio projeto"
espera "bloqueia git -C projeto commit"             2 main commit "git -C \"$T/repo\" commit -m x"
espera "bloqueia cd projeto/sub && git commit"      2 main commit "cd \"$T/repo/sub\" && git commit -m x"
espera "bloqueia projeto depois de cd em outro"     2 main commit \
  "cd \"$OUTRO\" && git commit -m a; cd \"$T/repo\" && git commit -m b"
espera "bloqueia caminho com variável desconhecida" 2 main commit 'git -C "$VAULT_X/a" commit -m x'
espera "bloqueia caminho que não é repositório"     2 main commit 'git -C /nao/existe commit -m x'
espera "bloqueia env antes do git commit"           2 main commit 'GIT_X=1 git commit -m x'
espera "bloqueia git commit em subshell"            2 main commit '(git commit -m x)'
espera "bloqueia push origin main via -C projeto"   2 feat/1-a push "git -C \"$T/repo\" push origin main"

echo
echo "Resultado: $PASS passaram, $FAIL falharam"
[ "$FAIL" -eq 0 ]
