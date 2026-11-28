# shellcheck shell=bash
# ============================================================
#  claude-segundo-cerebro — atalhos de terminal
#  Carregado pelo ~/.bashrc. Digite  atalhos  para ver a lista.
# ============================================================

_CEREBRO_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/segundo-cerebro/config"
# shellcheck source=/dev/null
[ -f "$_CEREBRO_CONF" ] && . "$_CEREBRO_CONF"
VAULT="${VAULT:-$HOME/segundo-cerebro}"
PROJETOS="${PROJETOS:-$HOME/projetos}"

unalias cerebro cerebro-push cerebro-pull cproj ccont novo-projeto \
        bom-dia boa-noite anota registrar gsave gcm 2>/dev/null

# ---------- internos ----------
_cerebro_sync() {
  ( cd "$VAULT" || exit 1
    git add -A
    git diff --cached --quiet || git commit -qm "cérebro: $(date '+%F %H:%M')"
    if git push -q 2>/dev/null; then echo "✓ cérebro enviado"
    else echo "⚠ push do cérebro falhou (sem remote?) — rode  cerebro-push  para ver o erro"; fi
  )
}

_cerebro_pull() { (cd "$VAULT" && git pull -q --ff-only 2>/dev/null); }

_daily_hoje() { echo "$VAULT/Daily/$(date +%F).md"; }

_criar_daily() {
  local f; f=$(_daily_hoje)
  [ -f "$f" ] && return 0
  mkdir -p "$VAULT/Daily"
  sed -e "s|{{date:YYYY-MM-DD}}|$(date +%F)|g" \
      -e "s|{{date:GGGG-\[W\]WW}}|$(date +%G-W%V)|g" \
      -e "s|{{date:dddd, DD/MM/YYYY}}|$(date '+%A, %d/%m/%Y')|g" \
      "$VAULT/Templates/Daily.md" > "$f"
  echo "✓ nota de hoje criada: Daily/$(date +%F).md"
}

_prompt_projeto() {  # $1 = nome do projeto
  echo "Antes de começar: leia $VAULT/CLAUDE.md e $VAULT/INDEX.md. \
Procure a nota do projeto \"$1\" em $VAULT/Projetos/ (comece pela seção Handoff) e as notas de $VAULT/Daily/ que citam [[$1]]. \
Me dê um resumo curto do contexto, do que está pendente e do próximo passo. \
Durante o trabalho, siga as regras do CLAUDE.md do cérebro; ao terminar uma tarefa, sugira /registrar."
}

# ---------- rotina diária ----------
bom-dia() {
  _cerebro_pull
  _criar_daily
  ( xdg-open "obsidian://open?vault=$(basename "$VAULT")&file=Daily%2F$(date +%F)" >/dev/null 2>&1 & )
  local hoje semana extra=""
  hoje=$(date +%F); semana=$(date +%G-W%V)
  if [ "$(date +%u)" = 1 ] && [ ! -f "$VAULT/Semanas/$semana.md" ]; then
    extra=" Hoje é segunda-feira: crie também Semanas/$semana.md a partir de Templates/Semana.md, com o foco da semana ligado aos objetivos."
  fi
  cd "$VAULT" && claude "Bom dia! Monte meu plano de hoje. Leia Objetivos.md, a nota diária mais recente ANTES de hoje em Daily/ (seções 'Amanhã', tarefas abertas e 'Caixa de entrada'), a nota da semana atual em Semanas/ se existir, e os projetos com status ativo em Projetos/. Se Objetivos.md ainda estiver com os campos de exemplo, me entreviste rapidamente para preenchê-lo primeiro. Proponha no máximo 3 prioridades para hoje, cada uma ligada a um [[projeto]] ou a [[Objetivos]], mais algumas tarefas menores. Seja breve. Depois que eu confirmar, escreva o plano em Daily/$hoje.md nas seções 'Prioridades (máx. 3)' e 'Outras tarefas'.$extra"
}

anota() {
  if [ -z "$*" ]; then echo 'uso: anota "texto"'; return 1; fi
  _criar_daily >/dev/null
  printf -- '- %s %s\n' "$(date +%H:%M)" "$*" >> "$(_daily_hoje)"
  echo "✓ anotado na caixa de entrada de hoje"
}

boa-noite() {
  _criar_daily >/dev/null
  cd "$VAULT" && claude "Vamos fechar o dia, de forma breve. Na nota Daily/$(date +%F).md: (1) pergunte o que eu concluí e marque as tarefas feitas com [x]; (2) escreva um resumo de até 5 linhas em 'Registro', com [[links]] dos projetos, e preencha 'Projetos tocados'; (3) processe a 'Caixa de entrada': cada item vira tarefa para amanhã, nota em Ideias/, atualização de um projeto, ou é descartado — pergunte se tiver dúvida — e deixe a seção vazia; (4) liste em 'Amanhã' as tarefas abertas que continuam. Atualize as notas de projeto que mudaram."
  _cerebro_sync
}

# ---------- projetos ----------
cerebro() { cd "$VAULT" && claude "$@"; }

cproj() {
  cd "${1:-.}" || return
  local nome; nome=$(basename "$(git rev-parse --show-toplevel 2>/dev/null || pwd)")
  _cerebro_pull
  claude --add-dir "$VAULT" "$(_prompt_projeto "$nome")"
  _cerebro_sync
}

ccont() {
  _cerebro_pull
  claude -c --add-dir "$VAULT"
  _cerebro_sync
}

novo-projeto() {
  if [ -z "$1" ]; then echo "uso: novo-projeto nome-do-projeto"; return 1; fi
  local nome="$1" dir="$PROJETOS/$1" nota="$VAULT/Projetos/$1.md" hoje
  hoje=$(date +%F)
  mkdir -p "$dir" && cd "$dir" || return
  [ -d .git ] || git init -q -b main
  if [ ! -f "$nota" ]; then
    sed -e "s|{{title}}|$nome|g" -e "s|{{date:YYYY-MM-DD}}|$hoje|g" \
        -e "s|^status: ativo$|status: ativo\npasta: $dir|" \
        "$VAULT/Templates/Projeto.md" > "$nota"
    echo "✓ nota criada no cérebro: Projetos/$nome.md"
  fi
  echo "✓ pasta do projeto: $dir"
  cproj "$dir"
}

registrar() {
  claude -c "/registrar $*"
  _cerebro_sync
}

cerebro-push() { _cerebro_sync; }
cerebro-pull() { (cd "$VAULT" && git pull); }

# ---------- Git (qualquer repositório) ----------
alias gst='git status -sb'
alias gadd='git add -A'
gcm()   { git commit -m "${*:-atualiza}"; }
alias gps='git push'
alias gpl='git pull'
alias glg='git log --oneline --graph -15'
alias gdf='git diff'
gsave() { git add -A && git commit -m "${*:-atualiza}" && git push; }

# ---------- ajuda ----------
atalhos() {
  cat <<'EOF'
ROTINA DIÁRIA
  bom-dia             ao ligar: plano do dia com até 3 prioridades
  anota "texto"       captura rápida na caixa de entrada de hoje
  boa-noite           antes de desligar: fecha o dia e sincroniza

PROJETOS
  novo-projeto nome   cria a pasta + nota no cérebro e abre o Claude
  cproj [pasta]       abre o Claude no projeto lendo o cérebro
  ccont               continua a última conversa do projeto atual
  registrar [obs]     registra no cérebro a última conversa do projeto
  /registrar [obs]    (dentro do Claude) o mesmo, na conversa atual
  cerebro             abre o Claude dentro do próprio cérebro

SINCRONIZAÇÃO
  cerebro-push        salva e envia o cérebro
  cerebro-pull        puxa o cérebro

GIT (qualquer repositório)
  gst · gadd · gcm msg · gps · gpl · gsave msg · glg · gdf
EOF
}
