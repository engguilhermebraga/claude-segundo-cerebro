#!/usr/bin/env bash
# Hook pre-push (lefthook): roda os testes antes de enviar.
set -euo pipefail

if [ -f go.mod ]; then
  go test -short ./...
  exit 0
fi

# Até o Épico 2: a suíte em Bash da v1 e os testes avulsos (tests/test-*.sh).
bash tests/run-tests.sh
for t in tests/test-*.sh; do
  [ -f "$t" ] || continue
  bash "$t"
done
