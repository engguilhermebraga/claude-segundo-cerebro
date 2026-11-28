#!/usr/bin/env bash
# claude-segundo-cerebro — instalador
# Cria (ou completa) um vault do Obsidian integrado ao Claude Code, com memória
# de projetos, rotina diária e sincronização automática via Git.
#
# Uso: ./install.sh [opções]
#   --vault CAMINHO     pasta do vault (padrão: ~/segundo-cerebro)
#   --projetos CAMINHO  pasta dos projetos de código (padrão: ~/projetos)
#   --nome "Seu Nome"   preenche a seção "Quem sou" do CLAUDE.md
#   --github NOME       cria um repositório PRIVADO no GitHub (requer gh) e envia o vault
#   -y, --yes           não faz perguntas (usa os padrões)
#   -h, --help          mostra esta ajuda
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(cat "$SRC/VERSION" 2>/dev/null || echo dev)"
VAULT="$HOME/segundo-cerebro"
PROJETOS="$HOME/projetos"
NOME=""
GITHUB=""
YES=0

ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
info() { printf '  • %s\n' "$*"; }
warn() { printf '  \033[33m⚠\033[0m %s\n' "$*"; }
die()  { printf '  \033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }
ajuda() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0; }

while [ $# -gt 0 ]; do
  case "$1" in
    --vault)    VAULT="${2:?--vault precisa de um caminho}"; shift 2 ;;
    --projetos) PROJETOS="${2:?--projetos precisa de um caminho}"; shift 2 ;;
    --nome)     NOME="${2:?--nome precisa de um valor}"; shift 2 ;;
    --github)   GITHUB="${2:?--github precisa do nome do repositório}"; shift 2 ;;
    -y|--yes)   YES=1; shift ;;
    -h|--help)  ajuda ;;
    *) die "opção desconhecida: $1 (use --help)" ;;
  esac
done

echo
echo "🧠 claude-segundo-cerebro v$VERSION"
echo

# ---------- 1. Dependências ----------
[ "$(uname -s)" = "Linux" ] || warn "Testado apenas no Linux. Em outros sistemas algo pode não funcionar."
command -v git >/dev/null     || die "git não encontrado. Instale com: sudo apt install git"
command -v python3 >/dev/null || die "python3 não encontrado. Instale com: sudo apt install python3"
if command -v claude >/dev/null; then ok "Claude Code encontrado"
else warn "Claude Code não encontrado. Instale depois: https://code.claude.com/docs"; fi
if [ -n "$GITHUB" ] && ! command -v gh >/dev/null; then
  die "--github precisa do GitHub CLI (gh). Instale com: sudo apt install gh"
fi

# ---------- 2. Perguntas (modo interativo) ----------
if [ "$YES" = 0 ] && [ -t 0 ]; then
  read -r -p "  Pasta do vault [$VAULT]: " r;  VAULT="${r:-$VAULT}"
  read -r -p "  Pasta dos projetos de código [$PROJETOS]: " r; PROJETOS="${r:-$PROJETOS}"
  if [ -z "$NOME" ]; then read -r -p "  Seu nome (opcional): " NOME; fi
  echo
fi
VAULT="${VAULT/#\~/$HOME}"
PROJETOS="${PROJETOS/#\~/$HOME}"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/segundo-cerebro"

# ---------- 3. Vault ----------
echo "Vault: $VAULT"
mkdir -p "$VAULT" "$PROJETOS"
# -n: nunca sobrescreve arquivos que você já tem
cp -rn "$SRC/vault-template/." "$VAULT/"
chmod +x "$VAULT/.claude/hooks/"*.sh
if [ -n "$NOME" ]; then
  sed -i "s|__NOME__|$NOME|" "$VAULT/CLAUDE.md"
else
  sed -i "s|__NOME__|(seu nome)|" "$VAULT/CLAUDE.md"
fi
ok "estrutura, modelos e regras do Claude (arquivos existentes foram mantidos)"

if ! git -C "$VAULT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git -C "$VAULT" init -q -b main
  ok "repositório git criado no vault"
fi
if git -C "$VAULT" config user.email >/dev/null; then
  git -C "$VAULT" add -A
  git -C "$VAULT" diff --cached --quiet || git -C "$VAULT" commit -qm "claude-segundo-cerebro: estrutura inicial"
  ok "commit inicial"
else
  warn "git sem nome/e-mail. Configure e faça o primeiro commit:"
  info 'git config --global user.name "Seu Nome"; git config --global user.email "voce@email.com"'
fi

# ---------- 4. Configuração e atalhos de terminal ----------
mkdir -p "$CONF_DIR"
printf 'VAULT="%s"\nPROJETOS="%s"\n' "$VAULT" "$PROJETOS" > "$CONF_DIR/config"
cp "$SRC/shell/cerebro.sh" "$CONF_DIR/cerebro.sh"
RC="$HOME/.bashrc"; touch "$RC"
if ! grep -q '# >>> claude-segundo-cerebro >>>' "$RC"; then
  cat >> "$RC" <<EOF

# >>> claude-segundo-cerebro >>>
[ -f "$CONF_DIR/cerebro.sh" ] && . "$CONF_DIR/cerebro.sh"
# <<< claude-segundo-cerebro <<<
EOF
fi
# Versão antiga (manual) dos atalhos: desativa para não conflitar
if grep -q '^source ~/.cerebro-atalhos.sh' "$RC"; then
  sed -i 's|^source ~/.cerebro-atalhos.sh|# source ~/.cerebro-atalhos.sh  # substituído pelo claude-segundo-cerebro|' "$RC"
  info "atalhos antigos (~/.cerebro-atalhos.sh) desativados no ~/.bashrc"
fi
ok "atalhos de terminal ($CONF_DIR/cerebro.sh)"

# ---------- 5. Claude Code: hook de contexto + /registrar ----------
mkdir -p "$HOME/.claude/hooks" "$HOME/.claude/skills/registrar"
cp "$SRC/claude/hooks/cerebro-recall.sh" "$HOME/.claude/hooks/cerebro-recall.sh"
chmod +x "$HOME/.claude/hooks/cerebro-recall.sh"
sed "s|__VAULT__|$VAULT|g" "$SRC/claude/skills/registrar/SKILL.md" > "$HOME/.claude/skills/registrar/SKILL.md"
ok "comando /registrar e hook de contexto"

S="$HOME/.claude/settings.json"
[ -f "$S" ] && cp "$S" "$S.bak-$(date +%Y%m%d%H%M%S)"
python3 - "$S" "$VAULT" <<'PY'
import json, os, sys
p, vault = sys.argv[1], sys.argv[2]
d = {}
if os.path.exists(p) and os.path.getsize(p) > 0:
    try:
        d = json.load(open(p))
    except Exception as e:
        sys.exit(f"  ✗ {p} não é um JSON válido ({e}). Corrija e rode de novo.")
cmd = 'bash "$HOME/.claude/hooks/cerebro-recall.sh"'
ss = d.setdefault("hooks", {}).setdefault("SessionStart", [])
if not any("cerebro-recall.sh" in h.get("command", "") for g in ss for h in g.get("hooks", [])):
    ss.append({"matcher": "startup|resume|clear|compact",
               "hooks": [{"type": "command", "command": cmd}]})
ad = d.setdefault("permissions", {}).setdefault("additionalDirectories", [])
if vault not in ad:
    ad.append(vault)
with open(p, "w") as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
PY
ok "~/.claude/settings.json atualizado (backup criado; nada existente foi removido)"

# ---------- 6. GitHub (opcional) ----------
if [ -n "$GITHUB" ]; then
  if git -C "$VAULT" remote get-url origin >/dev/null 2>&1; then
    info "o vault já tem remote 'origin'; pulei a criação no GitHub"
  else
    (cd "$VAULT" && gh repo create "$GITHUB" --private --source=. --remote=origin --push) \
      && ok "repositório privado '$GITHUB' criado e enviado" \
      || warn "não consegui criar no GitHub. Rode 'gh auth login' e tente de novo."
  fi
fi

echo
echo "Pronto! Próximos passos:"
echo "  1. source ~/.bashrc"
echo "  2. Abra a pasta $VAULT no Obsidian (Abrir pasta como cofre)"
echo "  3. bom-dia"
echo "  Digite  atalhos  para ver todos os comandos."
echo
