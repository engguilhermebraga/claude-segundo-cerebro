# rastro

Liga o Claude Code a um vault do Obsidian versionado com Git (memória de projeto entre sessões).
Antes se chamava `claude-segundo-cerebro`; a v1 ainda usa esse nome nos scripts e no marcador do `.bashrc` (não mudar: o `migrate` depende dele).
O plano em andamento é `docs/plano-fase-1.md`: reescrever a v1 (Bash) como uma CLI em Go + plugin do Claude Code (v2.0).

## Estado atual
- **v1.0.0 (tag `v1.0.0`)**, em Bash: `install.sh`, `uninstall.sh`, `shell/cerebro.sh` (atalhos),
  `claude/hooks/cerebro-recall.sh` (hook SessionStart), `claude/skills/registrar/`, `vault-template/`.
- Testes: `bash tests/run-tests.sh` (38 cenários num HOME temporário, com o `claude` simulado).
  Eles são a especificação de aceite da v2.
- Também `tests/test-guarda-git.sh` e `tests/test-commit-msg.sh`; Git hooks locais com lefthook (`lefthook.yml`).
- `.claude/hooks/guarda-git.sh` segue `-C` e `cd` e só aplica as regras ao próprio rastro (commit no vault passa).
  O filtro `if` cobre `git commit`, `git push` e as formas com `git -C`.
- Decisões em `docs/adr/`: 001 (CLI em Go, com medições do hook da v1) e 002 (nome `rastro`).
- Go 1.27.4 instalado em `~/.local/go` (sem sudo, no PATH pelo `~/.bashrc`); ShellCheck local só via Docker.
- CI: ShellCheck + testes (`.github/workflows/ci.yml`).
- Backlog da v2: milestone `v2.0.0` no GitHub, uma issue por tarefa, labels `cli`, `plugin`, `plataforma`, `docs`.

## Rumo da v2 (Épico 2 em diante)
- CLI em Go com `cobra`, estrutura `cmd/rastro/` + `internal/` (vault, recall, doctor, claudecfg, shell, gitx).
- Testes antes do código; o núcleo (`internal/`) com pelo menos 70% de cobertura.
- Mensagens ao usuário em pt-BR, isoladas num arquivo próprio (nada de texto espalhado no código).
- O Guilherme está aprendendo Go: explique em 1 ou 2 linhas cada idioma novo que usar.
- Binário, plugin e repositório se chamam `rastro` (ADR `docs/adr/002-nome-rastro.md`); a skill vira `/rastro:registrar`.

## Fluxo de Git (vale neste projeto, no lugar do `melhoria/<nome>` global)
- GitHub Flow: `main` sempre estável, um branch curto por issue, tudo entra por PR com CI verde e squash merge.
- Branch: `<tipo>/<nº da issue>-<assunto>` (ex.: `feat/12-doctor`, `chore/1-preparar-claude`).
- Commits e título do PR: Conventional Commits em português. Corpo do PR com `Closes #N`.
- Entregar com `/entregar`. Nunca push na `main`, nunca `--force`, nunca merge sem o Guilherme pedir.
- `.claude/hooks/guarda-git.sh` bloqueia commit/push na `main` e commit com testes falhando.
