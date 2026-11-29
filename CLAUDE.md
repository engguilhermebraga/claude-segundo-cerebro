# claude-segundo-cerebro

Liga o Claude Code a um vault do Obsidian versionado com Git (memória de projeto entre sessões).
O plano em andamento é `docs/plano-fase-1.md`: reescrever a v1 (Bash) como uma CLI em Go + plugin do Claude Code (v2.0).

## Estado atual
- **v1.0.0 (tag `v1.0.0`)**, em Bash: `install.sh`, `uninstall.sh`, `shell/cerebro.sh` (atalhos),
  `claude/hooks/cerebro-recall.sh` (hook SessionStart), `claude/skills/registrar/`, `vault-template/`.
- Testes: `bash tests/run-tests.sh` (38 cenários num HOME temporário, com o `claude` simulado).
  Eles são a especificação de aceite da v2.
- CI: ShellCheck + testes (`.github/workflows/ci.yml`).

## Rumo da v2 (Épico 2 em diante)
- CLI em Go com `cobra`, estrutura `cmd/cerebro/` + `internal/` (vault, recall, doctor, claudecfg, shell, gitx).
- Testes antes do código; o núcleo (`internal/`) com pelo menos 70% de cobertura.
- Mensagens ao usuário em pt-BR, isoladas num arquivo próprio (nada de texto espalhado no código).
- O Guilherme está aprendendo Go: explique em 1 ou 2 linhas cada idioma novo que usar.
- Nomes `cerebro` (binário) e `rastro` (plugin) são provisórios até o Épico 1 definir o nome.

## Fluxo de Git (vale neste projeto, no lugar do `melhoria/<nome>` global)
- GitHub Flow: `main` sempre estável, um branch curto por issue, tudo entra por PR com CI verde e squash merge.
- Branch: `<tipo>/<nº da issue>-<assunto>` (ex.: `feat/12-doctor`, `chore/1-preparar-claude`).
- Commits e título do PR: Conventional Commits em português. Corpo do PR com `Closes #N`.
- Entregar com `/entregar`. Nunca push na `main`, nunca `--force`, nunca merge sem o Guilherme pedir.
- `.claude/hooks/guarda-git.sh` bloqueia commit/push na `main` e commit com testes falhando.
