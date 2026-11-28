#!/usr/bin/env bash
# claude-segundo-cerebro — desinstalador
# Remove atalhos, hook, comando /registrar e as entradas no ~/.claude/settings.json.
# NUNCA apaga o seu vault nem as suas notas.
#
# Uso: ./uninstall.sh [-y]
set -euo pipefail

CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/segundo-cerebro"
VAULT=""
# shellcheck source=/dev/null
[ -f "$CONF_DIR/config" ] && . "$CONF_DIR/config"

if [ "${1:-}" != "-y" ] && [ -t 0 ]; then
  read -r -p "Remover a integração do claude-segundo-cerebro? Suas notas NÃO serão apagadas. [s/N] " r
  case "$r" in s|S|sim|y|Y) ;; *) echo "Cancelado."; exit 0 ;; esac
fi

RC="$HOME/.bashrc"
if [ -f "$RC" ]; then
  sed -i '/# >>> claude-segundo-cerebro >>>/,/# <<< claude-segundo-cerebro <<</d' "$RC"
  echo "✓ atalhos removidos do ~/.bashrc"
fi

rm -f "$HOME/.claude/hooks/cerebro-recall.sh"
rm -rf "$HOME/.claude/skills/registrar"
echo "✓ hook de contexto e /registrar removidos"

S="$HOME/.claude/settings.json"
if [ -f "$S" ]; then
  cp "$S" "$S.bak-$(date +%Y%m%d%H%M%S)"
  python3 - "$S" "$VAULT" <<'PY'
import json, sys
p, vault = sys.argv[1], sys.argv[2]
d = json.load(open(p))
ss = d.get("hooks", {}).get("SessionStart", [])
ss = [g for g in ss if not any("cerebro-recall.sh" in h.get("command", "") for h in g.get("hooks", []))]
if ss: d["hooks"]["SessionStart"] = ss
elif "hooks" in d:
    d["hooks"].pop("SessionStart", None)
    if not d["hooks"]: d.pop("hooks")
ad = d.get("permissions", {}).get("additionalDirectories")
if ad is not None and vault in ad:
    ad.remove(vault)
    if not ad: d["permissions"].pop("additionalDirectories")
    if not d["permissions"]: d.pop("permissions")
with open(p, "w") as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
PY
  echo "✓ ~/.claude/settings.json limpo (backup criado)"
fi

rm -rf "$CONF_DIR"
echo "✓ configuração removida"
echo
echo "Seu vault continua intacto${VAULT:+ em: $VAULT}."
echo "Abra um terminal novo para os atalhos sumirem."
