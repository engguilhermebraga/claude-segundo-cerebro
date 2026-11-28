#!/usr/bin/env bash
# Puxa alterações do GitHub ao abrir a sessão (ex.: notas editadas no celular).
# --ff-only nunca cria merge nem conflito: se não der, simplesmente não puxa.
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
git remote | grep -q . || exit 0
git pull --ff-only -q >/dev/null 2>&1
exit 0
