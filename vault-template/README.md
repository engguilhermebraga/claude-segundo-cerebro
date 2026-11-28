# Segundo cérebro

Vault do Obsidian integrado ao Claude Code, criado com o
[claude-segundo-cerebro](https://github.com/engguilhermebraga/claude-segundo-cerebro).

## Como funciona
- **Obsidian:** onde você lê e escreve. O plugin Obsidian Git pode sincronizar automaticamente.
- **Claude Code:** lê o `CLAUDE.md` (que importa o `INDEX.md`) ao abrir aqui. Nos seus projetos de código, um hook entrega o contexto guardado em `Projetos/`.
- **Git:** hooks fazem `pull` ao abrir e `commit + push` ao fim de cada resposta do Claude.

## Rotina
| Comando | Quando |
|---|---|
| `bom-dia` | Ao ligar: plano do dia com até 3 prioridades |
| `anota "texto"` | Captura rápida na caixa de entrada |
| `cproj` / `novo-projeto` | Trabalhar num projeto lendo o cérebro |
| `/registrar` | No Claude, ao terminar uma tarefa |
| `boa-noite` | Antes de desligar |
| `atalhos` | Lista todos os comandos |

Detalhes em `Referencias/Manual do Segundo Cerebro.md`.

## Recuperar algo
```bash
git log --oneline -- "Projetos/nota.md"          # histórico de uma nota
git restore --source=HASH "Projetos/nota.md"     # voltar uma versão
```
