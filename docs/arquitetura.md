# Arquitetura

## Componentes

| Componente | Onde fica | Papel |
|---|---|---|
| `CLAUDE.md` do vault | `<vault>/CLAUDE.md` | Regras do Claude dentro do vault; importa o `INDEX.md` com `@INDEX.md` |
| `INDEX.md` | `<vault>/INDEX.md` | Índice curto, carregado em toda sessão no vault |
| Hooks do vault | `<vault>/.claude/settings.json` e `hooks/` | `SessionStart` → `pull.sh` (git pull --ff-only); `Stop` → `commit.sh` (commit + push, assíncrono) |
| Hook de recall | `~/.claude/hooks/cerebro-recall.sh` | `SessionStart` global: em qualquer projeto, imprime o handoff, o status, as tarefas e as diárias da nota `Projetos/<nome>.md`. A saída vira contexto da sessão |
| Skill `/registrar` | `~/.claude/skills/registrar/SKILL.md` | Consolida a sessão: tarefas `[x]`, decisões, handoff, Daily e push do vault |
| Atalhos | `~/.config/segundo-cerebro/cerebro.sh` | Rotina (`bom-dia`, `anota`, `boa-noite`), projetos (`cproj`, `novo-projeto`) e Git |
| Configuração | `~/.config/segundo-cerebro/config` | `VAULT` e `PROJETOS`, lidos pelo hook e pelos atalhos |
| Permissões | `~/.claude/settings.json` → `permissions.additionalDirectories` | Dá ao Claude acesso ao vault a partir de qualquer projeto |

## Sessão num projeto de código

```mermaid
sequenceDiagram
    actor U as Você
    participant CC as Claude Code
    participant H as cerebro-recall.sh
    participant V as Vault (Git)
    participant GH as GitHub

    U->>CC: claude (em ~/projetos/minha-api)
    CC->>H: SessionStart
    H->>V: git pull --ff-only
    H-->>CC: handoff + status + tarefas + diárias de "minha-api"
    U->>CC: trabalha na tarefa
    U->>CC: /registrar
    CC->>V: atualiza Projetos/minha-api.md e Daily/hoje.md
    CC->>GH: git -C vault commit + push
```

## Sessão dentro do vault

```mermaid
sequenceDiagram
    actor U as Você
    participant CC as Claude Code
    participant V as Vault
    participant GH as GitHub

    U->>CC: bom-dia (cd vault && claude "...")
    CC->>V: SessionStart → pull.sh
    CC->>V: lê CLAUDE.md + INDEX.md, Objetivos, Daily anterior
    CC-->>U: propõe até 3 prioridades
    U->>CC: confirma
    CC->>V: escreve Daily/hoje.md
    CC->>GH: Stop → commit.sh (commit + push)
```

## Ligação projeto ↔ nota

O nome da pasta raiz do repositório (`git rev-parse --show-toplevel`) é o nome da nota:

```text
~/projetos/minha-api/        ←→   <vault>/Projetos/minha-api.md
```

As notas diárias citam o projeto com `[[minha-api]]`. O hook e o Claude usam esses links para reconstruir o histórico, e o Obsidian para desenhar o grafo.

## Formato do handoff

Escrito pelo `/registrar` e lido pelo hook:

```markdown
## Handoff
_Atualizado em AAAA-MM-DD HH:MM_
- **Onde parei:**
- **O que funcionou:**
- **O que falhou / tentativas descartadas:**
- **Em aberto:**
- **Próximo passo:**
- **Branch / PR:**
```
