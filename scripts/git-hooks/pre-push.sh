#!/usr/bin/env bash
# Hook pre-push (lefthook): roda os testes antes de enviar.
set -euo pipefail

if [ -f go.mod ]; then
  go test -short ./...
fi

# Enquanto a v1 existir: a suíte em Bash e os testes avulsos (tests/test-*.sh).
bash tests/run-tests.sh
for t in tests/test-*.sh; do
  [ -f "$t" ] || continue
  bash "$t"
done
