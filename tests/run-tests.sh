#!/usr/bin/env bash
# Testes de ponta a ponta em um HOME isolado, com o `claude` simulado.
# Uso: bash tests/run-tests.sh
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME" "$T/bin"
export XDG_CONFIG_HOME="$HOME/.config"
export PATH="$T/bin:$PATH"
VAULT="$HOME/cerebro com espaço"
PROJ="$HOME/projetos"
CALLS="$T/claude-calls.log"

# claude e xdg-open simulados
cat > "$T/bin/claude" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$CALLS"
EOF
printf '#!/bin/sh\nexit 0\n' > "$T/bin/xdg-open"
chmod +x "$T/bin/"*
git config --global user.email "teste@exemplo.com"
git config --global user.name "Teste"
git config --global init.defaultBranch main

PASS=0; FAIL=0
check() {  # check "descrição" comando...
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then PASS=$((PASS+1)); printf '  \033[32m✓\033[0m %s\n' "$desc"
  else FAIL=$((FAIL+1)); printf '  \033[31m✗\033[0m %s\n' "$desc"; fi
}
contains() { grep -qF -- "$2" "$1"; }
count() { grep -cF -- "$2" "$1"; }

echo "== instalação"
mkdir -p "$HOME/.claude"
echo '{"model":"claude-opus-5-5","permissions":{"allow":["Bash(make test)"]}}' > "$HOME/.claude/settings.json"
bash "$ROOT/install.sh" --vault "$VAULT" --projetos "$PROJ" --nome "Maria Teste" -y > "$T/install.log" 2>&1
check "instalador termina sem erro" test $? -eq 0
check "CLAUDE.md do vault com o nome" contains "$VAULT/CLAUDE.md" "Nome: Maria Teste"
check "modelos copiados" test -f "$VAULT/Templates/Daily.md"
check "hooks do vault executáveis" test -x "$VAULT/.claude/hooks/commit.sh"
check "vault é repositório git com commit" git -C "$VAULT" log -1
check "arquivo de configuração" contains "$XDG_CONFIG_HOME/segundo-cerebro/config" "VAULT=\"$VAULT\""
check "skill /registrar com o caminho do vault" contains "$HOME/.claude/skills/registrar/SKILL.md" "$VAULT"
check "skill sem placeholder" bash -c "! grep -q __VAULT__ '$HOME/.claude/skills/registrar/SKILL.md'"
check "settings mantém chaves existentes" contains "$HOME/.claude/settings.json" '"model": "claude-opus-5-5"'
check "settings mantém permissões existentes" contains "$HOME/.claude/settings.json" "Bash(make test)"
check "settings com hook SessionStart" contains "$HOME/.claude/settings.json" "cerebro-recall.sh"
check "settings com acesso ao vault" contains "$HOME/.claude/settings.json" "$VAULT"
check "backup do settings criado" bash -c "ls '$HOME/.claude/' | grep -q 'settings.json.bak-'"

echo "== idempotência e preservação"
echo "minha anotação pessoal" >> "$VAULT/INDEX.md"
bash "$ROOT/install.sh" --vault "$VAULT" --projetos "$PROJ" -y > /dev/null 2>&1
check "segunda instalação sem erro" test $? -eq 0
check "INDEX.md do usuário preservado" contains "$VAULT/INDEX.md" "minha anotação pessoal"
check "bloco no .bashrc não duplica" test "$(count "$HOME/.bashrc" '# >>> claude-segundo-cerebro >>>')" -eq 1
check "hook não duplica" test "$(count "$HOME/.claude/settings.json" 'cerebro-recall.sh')" -eq 1

echo "== hook de contexto (recall)"
mkdir -p "$PROJ/meu-app" && git -C "$PROJ/meu-app" init -q
cat > "$VAULT/Projetos/meu-app.md" <<'EOF'
---
tags: [projeto]
status: ativo
---
# meu-app
## Status atual
- Login pronto
## Handoff
- **Onde parei:** testes do cadastro
## Próximos passos
- [ ] Escrever testes do cadastro
EOF
printf -- '## Registro\n- Fiz o login do [[meu-app]]\n' > "$VAULT/Daily/2026-01-02.md"
OUT="$(CLAUDE_PROJECT_DIR="$PROJ/meu-app" bash "$HOME/.claude/hooks/cerebro-recall.sh")"
check "mostra o handoff" grep -q "Onde parei" <<<"$OUT"
check "mostra tarefas abertas" grep -q "Escrever testes do cadastro" <<<"$OUT"
check "mostra diárias que citam o projeto" grep -q "Fiz o login" <<<"$OUT"
OUT2="$(CLAUDE_PROJECT_DIR="$PROJ/sem-nota" bash "$HOME/.claude/hooks/cerebro-recall.sh")"
check "projeto sem nota sugere /registrar" grep -q "/registrar" <<<"$OUT2"
OUT3="$(CLAUDE_PROJECT_DIR="$VAULT" bash "$HOME/.claude/hooks/cerebro-recall.sh")"
check "silencioso dentro do vault" test -z "$OUT3"

echo "== atalhos de terminal"
SH="$XDG_CONFIG_HOME/segundo-cerebro/cerebro.sh"
HOJE="$(date +%F)"
bash -c ". '$SH'; anota 'ligar para o cliente'" >/dev/null
check "anota cria a nota do dia" test -f "$VAULT/Daily/$HOJE.md"
check "anota grava na caixa de entrada" contains "$VAULT/Daily/$HOJE.md" "ligar para o cliente"
check "nota do dia sem variáveis do modelo" bash -c "! grep -q '{{date' '$VAULT/Daily/$HOJE.md'"
bash -c ". '$SH'; novo-projeto api-teste" >/dev/null 2>&1
check "novo-projeto cria a pasta com git" test -d "$PROJ/api-teste/.git"
check "novo-projeto cria a nota" contains "$VAULT/Projetos/api-teste.md" "# api-teste"
check "novo-projeto abre o Claude com acesso ao vault" contains "$CALLS" "--add-dir $VAULT"
bash -c ". '$SH'; bom-dia" >/dev/null 2>&1
check "bom-dia abre o Claude com o plano do dia" contains "$CALLS" "Monte meu plano de hoje"
check "atalhos lista os comandos" bash -c ". '$SH'; atalhos | grep -q 'bom-dia'"

echo "== sincronização (hook de commit do vault)"
git init -q --bare "$T/remoto.git"
git -C "$VAULT" remote add origin "$T/remoto.git"
git -C "$VAULT" push -q -u origin main >/dev/null 2>&1
echo "nova ideia" > "$VAULT/Ideias/teste.md"
CLAUDE_PROJECT_DIR="$VAULT" bash "$VAULT/.claude/hooks/commit.sh"
check "commit.sh envia ao remoto" bash -c "git --git-dir='$T/remoto.git' log --oneline main | grep -q 'cérebro:'"

echo "== desinstalação"
bash "$ROOT/uninstall.sh" -y > /dev/null 2>&1
check "desinstalador termina sem erro" test $? -eq 0
check "bloco removido do .bashrc" bash -c "! grep -q 'claude-segundo-cerebro' '$HOME/.bashrc'"
check "hook removido" test ! -e "$HOME/.claude/hooks/cerebro-recall.sh"
check "skill removida" test ! -e "$HOME/.claude/skills/registrar"
check "settings sem o hook" bash -c "! grep -q cerebro-recall '$HOME/.claude/settings.json'"
check "settings mantém o que era do usuário" contains "$HOME/.claude/settings.json" "Bash(make test)"
check "vault intacto" test -f "$VAULT/Ideias/teste.md"

echo
echo "Resultado: $PASS passaram, $FAIL falharam"
[ "$FAIL" -eq 0 ]
