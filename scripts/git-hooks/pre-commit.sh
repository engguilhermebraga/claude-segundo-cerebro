#!/usr/bin/env bash
# Hook pre-commit (lefthook): ShellCheck nos .sh do commit; gofmt e golangci-lint quando houver Go.
set -euo pipefail

mapfile -t sh_files < <(git diff --cached --name-only --diff-filter=ACMR -- '*.sh')
if [ "${#sh_files[@]}" -gt 0 ]; then
  if command -v shellcheck >/dev/null 2>&1; then
    shellcheck --severity=error "${sh_files[@]}"
  else
    echo "shellcheck não instalado: verificação pulada (o CI verifica)." >&2
  fi
fi

if [ -f go.mod ]; then
  mapfile -t go_files < <(git diff --cached --name-only --diff-filter=ACMR -- '*.go')
  if [ "${#go_files[@]}" -gt 0 ]; then
    mal_formatados="$(gofmt -l "${go_files[@]}")"
    if [ -n "$mal_formatados" ]; then
      echo "Arquivos sem gofmt (rode gofmt -w):" >&2
      echo "$mal_formatados" >&2
      exit 1
    fi
  fi
  if command -v golangci-lint >/dev/null 2>&1; then
    golangci-lint run --new-from-rev=HEAD
  else
    echo "golangci-lint não instalado: verificação pulada (o CI verifica)." >&2
  fi
fi
