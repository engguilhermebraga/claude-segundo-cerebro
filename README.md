<div align="center">

# 🧠 rastro

**Um segundo cérebro no Obsidian que o Claude Code lê, atualiza e sincroniza sozinho.**

[![CI](https://github.com/engguilhermebraga/rastro/actions/workflows/ci.yml/badge.svg)](https://github.com/engguilhermebraga/rastro/actions/workflows/ci.yml)
![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue)
![Bash](https://img.shields.io/badge/feito%20com-Bash-4EAA25?logo=gnubash&logoColor=white)
![Claude Code](https://img.shields.io/badge/Claude%20Code-hooks%20%2B%20skills-D97757)
![Obsidian](https://img.shields.io/badge/Obsidian-vault-7C3AED?logo=obsidian&logoColor=white)

[O que é](#-o-que-é-o-rastro) · [Instalação](#-instalação) · [Como funciona](#-como-funciona) · [Comandos](#-comandos) · [Decisões de projeto](#-decisões-de-projeto) · [English](#-english-summary)

</div>

---

## 👋 O que é o rastro

O **rastro** dá memória ao [Claude Code](https://code.claude.com/docs), o assistente de programação que roda no terminal. Ele guarda num vault do [Obsidian](https://obsidian.md) (uma pasta de anotações em Markdown) onde você parou em cada projeto.

**O problema:** toda conversa nova com o Claude começa do zero. Você volta na segunda-feira, abre o projeto e passa os primeiros minutos explicando de novo o que já fez, o que deu errado e o que falta.

**Como ele resolve:**

1. **Abra** o Claude num projeto, e ele já sabe onde você parou e o que está pendente.
2. **Rode** `/registrar` ao terminar, e ele anota o que foi feito e marca as tarefas concluídas.
3. **Guarde** tudo em arquivos Markdown, sincronizados num repositório privado no GitHub.

É como um diário de bordo que o Claude lê antes de começar e atualiza ao terminar.

**Por que "rastro"?** É o rastro do que você fez, para você nunca perder o fio. (Antes se chamava `claude-segundo-cerebro`.)

**Para quem é:**
- quem programa com o Claude Code e cansou de repetir o contexto;
- quem usa o Obsidian ou quer começar a usar;
- quem se perde entre tarefas e projetos.

> **Hoje:** a v1, em Bash, funciona no Linux. A v2, reescrita como uma CLI em Go, está em desenvolvimento.

## O que ele faz

O **rastro** conecta o [Claude Code](https://code.claude.com/docs) a um vault do [Obsidian](https://obsidian.md) versionado com Git:

- 🔁 **Memória entre sessões:** ao abrir o Claude em qualquer projeto, ele já recebe onde você parou, o que falhou, o que ficou aberto e as tarefas pendentes.
- ✍️ **Registro com um comando:** `/registrar` anota o que foi feito, marca as tarefas concluídas, escreve o *handoff* e atualiza a nota do dia.
- 🗓️ **Rotina que mantém o foco:** `bom-dia` monta o plano com **no máximo 3 prioridades** ligadas aos seus objetivos, `anota` captura distrações sem perder o fio, e `boa-noite` fecha o dia.
- ☁️ **Sincronização automática:** hooks fazem `pull` ao abrir e `commit + push` ao fim de cada resposta. Seu cérebro vira um repositório Git privado com histórico de tudo.
- 🕸️ **Grafo de conhecimento:** notas diárias, projetos e referências ligadas por `[[wikilinks]]`, prontas para a visualização em grafo do Obsidian.

```text
$ cd ~/projetos/minha-api && claude

# Segundo cérebro (Obsidian) — contexto do projeto "minha-api"
## Handoff
_Atualizado em 2026-11-27 22:40_
- **Onde parei:** CI corrigido, PR #3 aberto
- **O que falhou:** mvn rodava na pasta errada (pom.xml fica em app/)
- **Em aberto:** mover o segredo JWT para variável de ambiente
- **Próximo passo:** revisar o PR e fazer o merge
## Tarefas abertas (da nota)
- [ ] Segredo JWT fora do código
- [ ] Paginação nas listagens

> onde eu parei?
```

---

## ⚙️ Como funciona

```mermaid
flowchart LR
    subgraph voce["Você"]
        OB["Obsidian"]
        TE["Terminal<br/>bom-dia · anota · boa-noite"]
    end

    subgraph vault["Vault: Markdown + Git"]
        IX["CLAUDE.md + INDEX.md<br/>regras e índice"]
        PR["Projetos/<br/>status · tarefas · handoff"]
        DA["Daily/ Semanas/ Meses/"]
    end

    CC["Claude Code"]
    GH[("GitHub<br/>repositório privado")]

    OB <--> vault
    TE --> CC
    CC -- "SessionStart: recall" --> PR
    CC -- "/registrar: consolidate + handoff" --> PR
    CC -- "/registrar" --> DA
    vault -- "hooks: pull / commit + push" --> GH
```

O ciclo segue quatro etapas:

| Etapa | O que acontece | Peça do projeto |
|---|---|---|
| **Capture** | Você trabalha e captura ideias soltas com `anota` | `shell/cerebro.sh` |
| **Consolidate** | `/registrar` transforma a sessão em notas: tarefas `[x]`, decisões e registro do dia | `claude/skills/registrar` |
| **Recall** | Ao abrir o Claude num projeto, um hook injeta o contexto da nota do projeto | `claude/hooks/cerebro-recall.sh` |
| **Handoff** | A seção "Handoff" diz à próxima sessão onde parou, o que falhou e o próximo passo | `/registrar` + hook |

No próprio vault, o `CLAUDE.md` importa o `INDEX.md` (`@INDEX.md`). Assim o Claude carrega **só o índice** em toda sessão e busca as outras notas quando precisa, o que mantém o contexto enxuto mesmo com centenas de notas.

Mais detalhes em [docs/arquitetura.md](docs/arquitetura.md).

---

## 📦 Instalação

### Requisitos
- Linux com `bash`, `git` e `python3` (o CI roda no Ubuntu)
- [Claude Code](https://code.claude.com/docs) instalado e com login feito
- [Obsidian](https://obsidian.md)
- Opcional: [GitHub CLI](https://cli.github.com) (`gh`) para criar o repositório do vault

### Em 3 comandos

```bash
git clone https://github.com/engguilhermebraga/rastro.git
cd rastro
./install.sh
```

O instalador pergunta onde criar o vault e seu nome. Depois:

```bash
source ~/.bashrc
bom-dia
```

### Opções

| Opção | Descrição | Padrão |
|---|---|---|
| `--vault CAMINHO` | Pasta do vault (nova ou existente) | `~/segundo-cerebro` |
| `--projetos CAMINHO` | Pasta dos seus projetos de código | `~/projetos` |
| `--nome "Nome"` | Preenche a seção "Quem sou" do `CLAUDE.md` | — |
| `--github NOME` | Cria um repositório **privado** e envia o vault (requer `gh auth login`) | — |
| `-y`, `--yes` | Sem perguntas | — |

```bash
# Exemplo completo, sem perguntas
./install.sh --vault ~/cerebro --nome "Maria" --github meu-cerebro -y
```

> **Seguro para rodar de novo:** o instalador nunca sobrescreve notas existentes, faz backup do `~/.claude/settings.json` antes de alterar e não duplica configurações. Dá para instalar sobre um vault que você já tem.

### Configurar o Obsidian (uma vez)
1. **Abrir pasta como cofre** → escolha a pasta do vault.
2. *Plugins principais* → ative **Modelos** (pasta `Templates`) e **Notas diárias** (formato `YYYY-MM-DD`, pasta `Daily`, modelo `Templates/Daily`).
3. *Plugins da comunidade* → instale **Git** (Vinzent03) e ligue o *auto commit-and-sync*.
4. Opcional: na visualização em grafo, crie grupos de cor por pasta (`path:Projetos`, `path:Daily`, …).

---

## 🗓️ Rotina diária

```text
Ao ligar             Durante o dia                          Antes de desligar
─────────            ─────────────────────────────          ─────────────────
bom-dia        →     cproj ~/projetos/app                →  boa-noite
(até 3               anota "ligar para o cliente"
 prioridades)        /registrar ao terminar cada tarefa
```

A hierarquia que evita se perder:

```text
Objetivos.md (ano / trimestre)
   └── Projetos/ (cada projeto serve a um objetivo)
         └── Prioridades do dia (no máx. 3, cada uma com [[link]])
```

O manual completo vem dentro do vault: `Referencias/Manual do Segundo Cerebro.md`.

---

## ⌨️ Comandos

### Terminal

| Comando | O que faz |
|---|---|
| `bom-dia` | Puxa o vault, cria a nota do dia, abre o Obsidian e o Claude propõe até 3 prioridades |
| `anota "texto"` | Joga uma ideia ou tarefa na caixa de entrada de hoje |
| `boa-noite` | Marca o que foi feito, esvazia a caixa de entrada, prepara o amanhã e sincroniza |
| `novo-projeto nome` | Cria a pasta com git e a nota no cérebro, e abre o Claude |
| `cproj [pasta]` | Abre o Claude num projeto já com o contexto do cérebro |
| `ccont` | Continua a última conversa do projeto |
| `registrar [obs]` | Registra no cérebro a última conversa do projeto |
| `cerebro` | Abre o Claude dentro do vault (organizar, revisar semana/mês) |
| `cerebro-push` / `cerebro-pull` | Sincroniza manualmente |
| `atalhos` | Lista tudo |

Também inclui atalhos de Git para qualquer repositório: `gst`, `gsave "msg"`, `glg`, `gdf` e outros.

### Dentro do Claude Code

| Comando | O que faz |
|---|---|
| `/registrar [obs]` | Atualiza a nota do projeto (tarefas, decisões, handoff), a Daily, e envia ao GitHub |

Veja a referência completa, incluindo os comandos nativos mais úteis, em [docs/comandos.md](docs/comandos.md).

---

## 🗂️ Estrutura

<table>
<tr><th>Vault criado</th><th>Este repositório</th></tr>
<tr><td>

```text
segundo-cerebro/
├── CLAUDE.md      regras do Claude
├── INDEX.md       índice (lido sempre)
├── Objetivos.md   norte
├── Projetos/      1 nota por projeto
├── Daily/         1 nota por dia
├── Semanas/  Meses/
├── Ideias/  Referencias/  Trabalho/
├── Templates/     modelos
└── .claude/       hooks pull/commit
```

</td><td>

```text
rastro/
├── install.sh / uninstall.sh
├── vault-template/   vault inicial
├── claude/
│   ├── hooks/cerebro-recall.sh
│   └── skills/registrar/SKILL.md
├── shell/cerebro.sh  atalhos
├── tests/run-tests.sh
└── docs/
```

</td></tr>
</table>

O que é instalado fora do vault:
- `~/.config/segundo-cerebro/`: configuração e atalhos
- `~/.claude/hooks/cerebro-recall.sh` e `~/.claude/skills/registrar/`
- Entradas no `~/.claude/settings.json`: hook `SessionStart` e acesso ao vault
- Um bloco marcado no `~/.bashrc`

---

## 🎨 Personalização

- **Caminhos:** edite `~/.config/segundo-cerebro/config` (`VAULT=` e `PROJETOS=`).
- **Comportamento do Claude:** edite o `CLAUDE.md` do vault (quem você é, regras, formato).
- **Modelos de nota:** edite os arquivos em `Templates/`.
- **Regras para todos os projetos:** use o seu `~/.claude/CLAUDE.md`.

## 🧹 Desinstalar

```bash
./uninstall.sh
```

Remove atalhos, hook, `/registrar` e as entradas no `settings.json`, com backup. **O vault e as notas nunca são apagados.**

---

## 🧪 Testes

```bash
bash tests/run-tests.sh
```

São 38 verificações de ponta a ponta, rodando num `HOME` isolado com o `claude` simulado:
- instalação, idempotência e preservação de arquivos e configurações existentes;
- contexto do hook, atalhos de terminal e sincronização com um remoto Git;
- desinstalação limpa.

O CI (GitHub Actions) roda o ShellCheck e os testes a cada push e PR.

---

## 🧭 Decisões de projeto

- **Markdown + Git em vez de banco de dados:** as notas são legíveis por humanos, editáveis no Obsidian e versionadas. Nada fica preso a uma ferramenta.
- **Índice em vez de carregar tudo:** o Claude lê só o `INDEX.md` e a nota do projeto atual. O resto é buscado sob demanda. Isso mantém o custo de contexto baixo, independente do tamanho do vault.
- **Recall automático, registro deliberado:** o contexto entra sozinho (hook `SessionStart`), mas o registro acontece quando você roda `/registrar`. Assim as notas ficam curtas, revisáveis e sem ruído.
- **Mesmo nome, ligação automática:** a pasta `~/projetos/minha-api` corresponde à nota `Projetos/minha-api.md`, sem configuração por projeto.
- **Instalação não destrutiva:** `cp -n`, merge de JSON com backup e blocos marcados no `.bashrc`. Instalar de novo é seguro, e desinstalar remove só o que foi adicionado.
- **Bash puro:** zero dependências além de `git` e `python3`, que já vêm na maioria das distribuições.

## 🛣️ Roadmap

- [ ] Suporte a macOS (`sed`/`date` BSD) e zsh
- [ ] Windows via WSL documentado
- [ ] Captura automática opcional (hook que registra comandos e commits da sessão)
- [ ] Instalação com uma linha (`curl | bash`)
- [ ] Comando `/semana` para a revisão semanal

## 🤝 Contribuindo

Contribuições são bem-vindas! Veja [CONTRIBUTING.md](CONTRIBUTING.md). Problemas comuns estão em [docs/solucao-de-problemas.md](docs/solucao-de-problemas.md).

---

## 🌎 English summary

**rastro** (formerly `claude-segundo-cerebro`; Portuguese for "trail") turns an Obsidian vault into a persistent memory for Claude Code. A `SessionStart` hook injects each project's handoff (where you stopped, what failed, open tasks) when you open Claude in a repo. A `/registrar` skill consolidates the session back into Markdown notes: it checks off tasks, logs decisions, and updates the daily note. Git hooks keep the vault synced to a private GitHub repo. Shell shortcuts (`bom-dia`, `anota`, `boa-noite`) add a daily routine capped at 3 priorities. Install with `./install.sh` (Linux, bash, git, python3). The installer is idempotent and non-destructive, and it comes with 38 end-to-end tests. The interface and notes are in Brazilian Portuguese.

---

## 📄 Licença

[MIT](LICENSE) © 2026 Guilherme Braga

## 👤 Autor

**Guilherme Braga**, engenheiro de software
[GitHub @engguilhermebraga](https://github.com/engguilhermebraga) · Veja também: [agendamento-api](https://github.com/engguilhermebraga/agendamento-api)
