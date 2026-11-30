# Contribuindo

Obrigado pelo interesse! Este projeto é pequeno de propósito: scripts Bash legíveis e notas Markdown.

## Como contribuir
1. Faça um fork e crie um branch `<tipo>/<nº da issue>-<assunto>`: `git switch -c feat/12-doctor`
2. Ative os Git hooks locais (veja abaixo)
3. Faça a mudança, mantendo o estilo dos scripts existentes
4. Rode os testes: `go test ./...` (CLI v2, precisa do [Go](https://go.dev/dl/) na versão do `go.mod`), `bash tests/run-tests.sh` e `for t in tests/test-*.sh; do bash "$t"; done`
5. Se tiver o ShellCheck: `shellcheck install.sh uninstall.sh shell/cerebro.sh claude/hooks/*.sh`
6. Abra um Pull Request com título em Conventional Commits (ex.: `feat: comando doctor`) e `Closes #N` no corpo

## Git hooks locais (lefthook)
O [lefthook](https://lefthook.dev) roda verificações nos eventos do Git, antes de algo chegar ao CI.

```bash
npm install -g lefthook   # ou: brew install lefthook / go install github.com/evilmartians/lefthook/v2@latest
lefthook install          # liga os hooks do lefthook.yml neste clone
```

| Hook | O que faz |
| --- | --- |
| `commit-msg` | Exige Conventional Commits: `feat`, `fix`, `docs`, `ci`, `refactor`, `test` ou `chore` |
| `pre-commit` | ShellCheck nos `.sh` do commit (se instalado); `gofmt` e `golangci-lint` quando houver `go.mod` |
| `pre-push` | Testes: `go test -short ./...` com `go.mod`, e a suíte Bash e os `tests/test-*.sh` enquanto a v1 existir |

A lógica fica em `scripts/git-hooks/`. Para pular uma vez (evite): `LEFTHOOK=0 git commit ...`.

## Princípios
- **Não destrutivo:** nunca sobrescrever notas ou configurações do usuário sem backup.
- **Idempotente:** rodar o instalador duas vezes deve dar o mesmo resultado.
- **Contexto enxuto:** o hook de recall deve imprimir só o essencial.
- **Português primeiro:** a interface e as notas são em português do Brasil.

## Ideias
Veja o Roadmap no README. Suporte a macOS e zsh são as contribuições mais bem-vindas.
