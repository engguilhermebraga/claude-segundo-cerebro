#!/usr/bin/env bash
# claude-segundo-cerebro — hook SessionStart (global)
# Entrega ao Claude o contexto do projeto atual guardado no segundo cérebro.
# Tudo o que este script imprime vira contexto da sessão.

CONF="${XDG_CONFIG_HOME:-$HOME/.config}/segundo-cerebro/config"
# shellcheck source=/dev/null
[ -f "$CONF" ] && . "$CONF"
[ -n "${VAULT:-}" ] && [ -d "$VAULT" ] || exit 0

DIR="${CLAUDE_PROJECT_DIR:-$PWD}"
ROOT=$(git -C "$DIR" rev-parse --show-toplevel 2>/dev/null || echo "$DIR")

# Dentro do próprio vault, o CLAUDE.md dele já cuida do contexto
case "$ROOT" in "$VAULT"|"$VAULT"/*) exit 0 ;; esac
# Fora de projetos (ex.: a home), não faz nada
[ "$ROOT" = "$HOME" ] && exit 0

NOME=$(basename "$ROOT")
(cd "$VAULT" && timeout 5 git pull -q --ff-only >/dev/null 2>&1)
NOTA="$VAULT/Projetos/$NOME.md"

secao() {  # imprime a seção "## Título" da nota até a próxima seção
  awk -v h="## $1" '$0 ~ "^"h {f=1; print; next} /^## /{if (f) exit} f' "$NOTA"
}

echo "# Segundo cérebro (Obsidian) — contexto do projeto \"$NOME\""
echo "Vault: $VAULT (leia e edite lá quando precisar)."
echo

if [ -f "$NOTA" ]; then
  echo "Nota do projeto: Projetos/$NOME.md"
  echo
  secao "Handoff"
  echo
  secao "Status atual"
  echo
  echo "## Tarefas abertas (da nota)"
  grep -m 15 -- '- \[ \]' "$NOTA" || echo "- (nenhuma)"
  echo
  echo "## Últimas notas diárias que citam [[$NOME]]"
  grep -l "\[\[$NOME" "$VAULT"/Daily/*.md 2>/dev/null | sort -r | head -3 | while read -r f; do
    echo "- $(basename "$f" .md):"
    grep -m 3 "\[\[$NOME" "$f" | sed 's/^/    /'
  done
  echo
  echo "Ao concluir uma tarefa, o usuário roda /registrar para atualizar o cérebro."
else
  echo "Este projeto ainda não tem nota em Projetos/$NOME.md."
  echo "Se for um projeto contínuo, sugira ao usuário rodar /registrar para criá-la."
fi
exit 0
