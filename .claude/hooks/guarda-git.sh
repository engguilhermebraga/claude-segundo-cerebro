#!/usr/bin/env bash
# Guarda de Git do Claude Code (camada 4 do docs/plano-fase-1.md).
# Uso: guarda-git.sh commit|push  — chamado pelo hook PreToolUse.
# Sair com código 2 bloqueia o comando; o stderr vira instrução para o Claude.
#
# As regras (nada de commit/push na main, nada de push para a main, testes antes do commit)
# valem só para o repositório do projeto. Um commit em outro repositório, como o vault do
# segundo cérebro, passa. Na dúvida sobre a pasta do comando, o hook supõe que é o projeto.
acao="${1:-}"
entrada="$(cat 2>/dev/null || true)"   # JSON do hook, com o comando em tool_input.command

projeto="$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --show-toplevel 2>/dev/null)" || exit 0

# Com jq, o comando chega com as aspas intactas. Sem jq, o sed perde as aspas: nesse caso
# toda pasta é tratada como o projeto (o comportamento seguro de antes da issue #46).
if command -v jq >/dev/null 2>&1; then
  comando="$(printf '%s' "$entrada" | jq -r '.tool_input.command // empty' 2>/dev/null)"
  cwd="$(printf '%s' "$entrada" | jq -r '.cwd // empty' 2>/dev/null)"
  so_projeto=""
else
  comando="$(printf '%s' "$entrada" | tr '\n' ' ' \
    | sed -e 's/\\\\/ /g' -e 's/\\"/ /g' \
          -e 's/.*"command"[[:space:]]*:[[:space:]]*"//' -e 's/".*//' -e 's/\\[nt]/\n/g')"
  cwd=""
  so_projeto=1
fi
[ -n "$cwd" ] || cwd="$projeto"

# palavra TEXTO → lê a primeira palavra do shell em TEXTO (aspas simples e duplas, \ escapa).
# Deixa a palavra em PALAVRA, o resto em RESTO e, em ABERTA, 1 se houve $ ou ` fora de
# aspas simples (variável que o hook não sabe resolver, exceto $HOME).
palavra() {
  local s="$1" c q="" i=0 n=${#1}
  PALAVRA=""; ABERTA=""
  while [ "$i" -lt "$n" ] && [[ "${s:i:1}" == [[:space:]] ]]; do i=$((i+1)); done
  while [ "$i" -lt "$n" ]; do
    c="${s:i:1}"
    if [ "$q" = "'" ]; then
      if [ "$c" = "'" ]; then q=""; else PALAVRA+="$c"; fi
    elif [ "$c" = '\' ] && [ $((i+1)) -lt "$n" ]; then
      i=$((i+1)); PALAVRA+="${s:i:1}"
    elif [ "$q" = '"' ] && [ "$c" = '"' ]; then
      q=""
    elif [ -z "$q" ] && { [ "$c" = '"' ] || [ "$c" = "'" ]; }; then
      q="$c"
    elif [ -z "$q" ] && [[ "$c" == [[:space:]] ]]; then
      break
    else
      case "$c" in '$'|'`') PALAVRA+=$'\001';; *) PALAVRA+="$c";; esac
    fi
    i=$((i+1))
  done
  RESTO="${s:i}"
  # $HOME e ${HOME} viram o HOME; ~ no começo também. Qualquer outro $ deixa a palavra aberta.
  PALAVRA="${PALAVRA//$'\001'\{HOME\}/$HOME}"
  PALAVRA="${PALAVRA//$'\001'HOME/$HOME}"
  # shellcheck disable=SC2088  # aqui o ~ é o texto do comando, que o hook expande à mão
  case "$PALAVRA" in "~") PALAVRA="$HOME";; "~/"*) PALAVRA="$HOME/${PALAVRA#\~/}";; esac
  case "$PALAVRA" in *$'\001'*) ABERTA=1;; esac
}

# repo_de PASTA → imprime a raiz do repositório da pasta (relativa ao cwd atual), ou o
# projeto quando não dá para saber.
repo_de() {
  local d="$1"
  [ -n "$so_projeto" ] && { echo "$projeto"; return; }
  [ -n "$d" ] || { echo "$projeto"; return; }
  case "$d" in /*) ;; *) d="$pasta/$d";; esac
  git -C "$d" rev-parse --show-toplevel 2>/dev/null || echo "$projeto"
}

# Percorre os trechos do comando (separados por &&, ||, ;, | e quebras de linha), seguindo
# os `cd`, e guarda em trechos_alvo o resto de cada `git ... <acao>` que cai no projeto.
# Limite: uma linha de heredoc que comece com "git commit"/"git push" ainda é analisada.
pasta="$cwd"
trechos_alvo=""
while IFS= read -r trecho; do
  # tira espaços, ( e { do começo, e prefixos como VAR=valor, env, command, time, nohup
  trecho="${trecho#"${trecho%%[![:space:]({]*}"}"
  while [[ "$trecho" =~ ^([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*|env|command|time|nohup)[[:space:]]+(.*)$ ]]; do
    trecho="${BASH_REMATCH[2]}"
  done

  if [[ "$trecho" =~ ^cd([[:space:]]+(.*))?$ ]]; then
    palavra "${BASH_REMATCH[2]}"
    if [ -n "$ABERTA" ] || [ -n "$so_projeto" ]; then pasta="$projeto"
    elif [ -z "$PALAVRA" ]; then pasta="$HOME"
    else case "$PALAVRA" in /*) pasta="$PALAVRA";; *) pasta="$pasta/$PALAVRA";; esac
    fi
    continue
  fi

  [[ "$trecho" =~ ^git([[:space:]]|$) ]] || continue
  resto="${trecho#git}"; alvo="$pasta"; sub=""
  while :; do
    palavra "$resto"; resto="$RESTO"
    case "$PALAVRA" in
      -C) palavra "$resto"; resto="$RESTO"
          if [ -n "$ABERTA" ]; then alvo=""; else
            case "$PALAVRA" in /*) alvo="$PALAVRA";; *) alvo="$alvo/$PALAVRA";; esac
          fi ;;
      -c) palavra "$resto"; resto="$RESTO" ;;
      -*) ;;
      *)  sub="$PALAVRA"; break ;;
    esac
  done
  [ "$sub" = "$acao" ] || continue
  if [ "$(repo_de "$alvo")" = "$projeto" ]; then
    trechos_alvo+=" $resto "$'\n'
  fi
done < <(printf '%s\n' "$comando" | sed -E 's/(&&|\|\||;|\|)/\n/g')

# Nenhum commit/push de verdade no projeto: o filtro `if` do hook disparou por engano
# (texto que só cita git) ou o comando é em outro repositório.
[ -n "$trechos_alvo" ] || exit 0

cd "$projeto" || exit 0

if [ "$(git branch --show-current)" = "main" ]; then
  echo "Bloqueado: você está na main. Crie um branch: git switch -c <tipo>/<nº da issue>-<assunto> (ex.: feat/12-doctor)." >&2
  exit 2
fi

# Push explícito para a main a partir de outro branch: main, HEAD:main, x:refs/heads/main.
if [ "$acao" = "push" ] && printf '%s' "$trechos_alvo" \
    | grep -Eq '[[:space:]]([^[:space:]]*:)?(refs/heads/)?main([[:space:]]|$)'; then
  echo "Bloqueado: push para a main não é permitido. Envie o branch e abra um PR (/entregar)." >&2
  exit 2
fi

if [ "$acao" = "commit" ]; then
  # Go a partir do Épico 2 e, enquanto a v1 existir, também a suíte em Bash.
  if [ -f go.mod ]; then
    # O PATH do Claude Code pode ser anterior à instalação do Go: tenta os locais padrão.
    command -v go >/dev/null 2>&1 || PATH="$HOME/.local/go/bin:/usr/local/go/bin:$PATH"
    if ! command -v go >/dev/null 2>&1; then
      echo "Bloqueado: o Go não foi encontrado, e o commit precisa rodar go test. Instale o Go (ver CONTRIBUTING.md)." >&2
      exit 2
    fi
    if ! go test -short ./... >/dev/null 2>&1; then
      echo "Bloqueado: os testes falharam. Rode go test ./... e corrija antes do commit." >&2
      exit 2
    fi
  fi
  if [ -f tests/run-tests.sh ]; then
    if ! bash tests/run-tests.sh >/dev/null 2>&1; then
      echo "Bloqueado: os testes falharam. Rode bash tests/run-tests.sh e corrija antes do commit." >&2
      exit 2
    fi
  fi
fi

exit 0
