<!-- Exportado em 2026-11-29 do Doc "Plano da Fase 1" (https://claude.ai/artifact/HGw77jiuu1iFoKeBz98EuU). Os dois diagramas (arquitetura e cronograma) ficaram só no Doc. -->

# Plano da Fase 1: memória de projeto para devs

2026-11-28 · Guilherme Braga

## Objetivo e critérios de pronto

Em cerca de 6 semanas, sair de "scripts que funcionam no meu Linux" para uma **v2.0** com nome próprio, instalada com uma linha no Linux, no macOS e no WSL, e distribuída como CLI + plugin do Claude Code.

A Fase 1 está pronta quando:

- [ ] O nome e a marca estão definidos, sem "Claude" no nome, e o repositório foi renomeado (o GitHub redireciona o nome antigo)
- [ ] Uma linha (`curl -fsSL …/install.sh | sh`) instala o binário no Linux (x86_64 e arm64), no macOS (Intel e Apple Silicon) e no WSL
- [ ] `rastro init` cria ou completa um vault em menos de 1 minuto, sem perguntas obrigatórias
- [ ] `rastro doctor` detecta e explica pelo menos 8 problemas comuns, com o comando que resolve cada um
- [ ] Hooks e `/registrar` instalam de dentro do Claude Code, como plugin
- [ ] Os atalhos de terminal funcionam em bash e zsh
- [ ] O CI fica verde nos 3 sistemas e o núcleo da CLI tem pelo menos 70% de cobertura de testes
- [ ] Quem usa a v1.0.0 migra sem perder notas nem configurações, com teste automatizado
- [ ] A release v2.0.0 sai com changelog, binários e checksums

**Fora do escopo:** plugin do Obsidian, busca semântica, captura automática e planos pagos. Ficam para as Fases 2 e 3.

## Decisões de partida

A principal decisão é reescrever o núcleo como uma **CLI em Go**: um binário único resolve de uma vez macOS, WSL e a dependência de `python3` (ver `docs/adr/001-cli-em-go.md`). O binário, o plugin e o repositório se chamam `rastro` (decidido no Épico 1, ver `docs/adr/002-nome-rastro.md`).

| Decisão | Recomendação | Por quê | Alternativa descartada |
| --- | --- | --- | --- |
| Linguagem da CLI | Go | Binário único sem dependências, compilação cruzada para Linux, macOS e WSL, modelos embutidos no binário (`embed`) e testes de unidade. O tempo do hook está no `git pull`, não na linguagem (ADR 001) | Rust (curva maior), Bash (não resolve macOS nem o merge de JSON), Java (exige um Java instalado; o native-image não faz compilação cruzada) |
| Configuração | `~/.config/rastro/config.toml` | Formato legível e tipado, lê igual em todo sistema | Variáveis de shell, como na v1 |
| Atalhos de terminal | `eval "$(rastro shell-init zsh)"` no rc | Mesmo padrão de ferramentas como zoxide e starship: um só lugar gera bash e zsh, e cada atalho vira um subcomando testável | Um arquivo `.sh` por shell |
| Hooks e `/registrar` | Plugin do Claude Code, com o hook chamando `rastro hook recall` | Instala e atualiza de dentro do Claude; a lógica fica na CLI, onde tem testes | Copiar arquivos para `~/.claude`, como na v1 |
| Modelos do vault | Embutidos e versionados na CLI | `rastro update` sabe o que mudou e oferece atualizar sem sobrescrever notas | Pasta `vault-template/` solta |
| Compatibilidade | `rastro migrate` detecta a v1 e converte | Quem já usa não perde nada | Pedir reinstalação do zero |
| Licença | Continua MIT | O núcleo aberto gera adoção e mantém o valor de portfólio | — |
| Idioma | Português primeiro, textos isolados num arquivo de mensagens | A tradução para inglês fica barata na Fase 2 | Textos espalhados no código |

**Nome (decidido: `rastro`).** Critérios: curto, fácil de digitar no terminal, sem "Claude", com o nome livre no GitHub e um domínio disponível. Opções para testar: _Rastro_ (o caminho que você deixa, em português), _Handoff_ (o conceito central do produto) e _Cerebro.dev_.

- [x] Pergunta em aberto: qual nome, e o domínio está livre? → `rastro`; `rastro.sh` sem DNS em 2026-11-29 (confirmar no registrador). Detalhes no ADR 002.

## Arquitetura alvo

A v2 separa três peças: a **CLI** (toda a lógica, com testes), o **plugin do Claude Code** (hooks e skills que só chamam a CLI) e o **vault** (só Markdown + Git, sem código).

_[gráfico/diagrama no Doc original]_

```text
rastro/                          ← repositório
├── cmd/rastro/main.go          ← ponto de entrada da CLI
├── internal/
│   ├── vault/      init, update, migrações, modelos embutidos
│   ├── recall/     monta o contexto do projeto (hook)
│   ├── doctor/     verificações e correções sugeridas
│   ├── claudecfg/  merge seguro do ~/.claude/settings.json
│   ├── shell/      gera atalhos para bash e zsh
│   └── gitx/       pull, commit e push do vault
├── templates/                   ← vault inicial (embutido no binário)
├── plugin/                      ← plugin do Claude Code
│   ├── .claude-plugin/plugin.json
│   ├── hooks/hooks.json         SessionStart → rastro hook recall
│   └── skills/registrar/SKILL.md
├── .claude-plugin/marketplace.json
├── install.sh                   ← instalador de uma linha (baixa o binário)
├── .goreleaser.yaml
└── docs/  (arquitetura, comandos, ADRs)
```

O que fica em cada lugar na máquina do usuário:

| Local | Conteúdo | Quem cria |
| --- | --- | --- |
| `~/.local/bin/rastro` | O binário | `install.sh` |
| `~/.config/rastro/config.toml` | Caminho do vault e dos projetos | `rastro init` |
| `~/.claude/plugins/` | Plugin com hook e `/registrar` | `claude plugin install` |
| `~/.claude/settings.json` | Acesso ao vault (`additionalDirectories`) | `rastro init`, com backup |
| Linha no `~/.bashrc` ou `~/.zshrc` | `eval "$(rastro shell-init …)"` | `rastro init` |
| O vault | Notas, modelos e hooks de pull/commit | `rastro init` |

Uma consequência de usar plugin: as skills de plugin ganham o nome do plugin como prefixo, então `/registrar` passa a ser chamado como `/rastro:registrar` (ou o nome escolhido). Vale escolher um nome curto pensando nisso.

## Épico 1: renomear e preparar o repositório

Duração: 2 a 3 dias. Entrega: repositório com o nome novo e o backlog da v2 organizado em issues.

- [x] Marcar a versão atual com `git tag v1.0.0 && git push --tags` antes de qualquer mudança, para quem quiser continuar na v1
- [x] Escolher o nome pelos critérios das decisões de partida e conferir GitHub, domínio e Homebrew
- [ ] Renomear com `gh repo rename <nome>` (o GitHub redireciona o endereço antigo)
- [ ] Renomear também a pasta local e a nota do vault para o mesmo nome (`mv`), senão o contexto do projeto deixa de ser encontrado
- [ ] Atualizar README, selos e descrição, com uma linha explicando o nome
- [x] Criar a milestone `v2.0.0`, as labels (`cli`, `plugin`, `plataforma`, `docs`) e uma issue por tarefa dos épicos 2 a 5
- [x] Configurar o fluxo de Git da seção "Fluxo de Git e automação" (regras da `main`, hooks e `/entregar`)
- [ ] Registrar a decisão em `docs/adr/001-cli-em-go.md` (contexto, decisão, alternativas, consequências)
- [ ] Criar uma imagem de prévia social simples (nome + frase), usada quando o link for compartilhado

**Pronto quando:** o link antigo abre o repositório novo, e cada tarefa da Fase 1 tem uma issue na milestone.

## Épico 2: CLI única

Duração: cerca de 2 semanas. Entrega: o binário `rastro`, que faz tudo o que a v1 faz e mais `doctor`, `status`, `update` e `migrate`.

| Comando | O que faz | Substitui na v1 |
| --- | --- | --- |
| `rastro init` | Cria ou completa o vault, a configuração, o acesso no `settings.json` e a linha no rc | `install.sh` |
| `rastro doctor [--fix]` | Verifica o setup e mostra o comando que corrige cada problema; `--fix` aplica as correções seguras | — |
| `rastro status` | Vault, última sincronização, projetos ativos e prioridades de hoje | — |
| `rastro dia` / `noite` | Rotina de abrir e fechar o dia | `bom-dia` / `boa-noite` |
| `rastro anota "texto"` | Captura na caixa de entrada | `anota` |
| `rastro proj [pasta]` / `novo <nome>` | Abre ou cria um projeto com o contexto do vault | `cproj` / `novo-projeto` |
| `rastro sync` | Pull, commit e push do vault | `cerebro-push` / `cerebro-pull` |
| `rastro hook recall` | Imprime o contexto do projeto (chamado pelo plugin) | `cerebro-recall.sh` |
| `rastro update` | Atualiza o binário e oferece os modelos novos, mostrando a diferença antes | — |
| `rastro migrate` | Converte uma instalação v1 | — |
| `rastro uninstall` | Remove a integração e preserva o vault | `uninstall.sh` |
| `rastro shell-init bash\|zsh` | Gera os atalhos curtos (`bom-dia`, `anota`, …) como apelidos dos subcomandos | `cerebro.sh` |

O que o `doctor` verifica (cada item com o comando que resolve):

1. Claude Code instalado, e a versão
2. Git instalado, com nome e e-mail configurados
3. O vault existe e é um repositório Git
4. O branch principal se chama `main` (não `master`)
5. Existe um remote, e ele responde (`git ls-remote`)
6. A chave SSH autentica no GitHub
7. O plugin está instalado e ativo (`claude plugin list`)
8. O `settings.json` dá acesso ao vault
9. Os atalhos estão no rc do shell em uso
10. Hooks de terceiros chamam `python`, mas só existe `python3`
11. A pasta atual tem nota de projeto com o mesmo nome

Tarefas:

- [ ] Esqueleto com `cobra` (biblioteca de CLI em Go), `--version` e mensagens isoladas num arquivo
- [ ] `init` com as mesmas opções da v1: idempotente, sem sobrescrever notas, com backup do `settings.json`
- [ ] `hook recall`: porta o script da v1, com saída de no máximo 60 linhas e meta de menos de 200 ms
- [ ] `doctor` com as 11 verificações e `--fix` para as seguras (4, 8, 9)
- [ ] `status`, `dia`, `noite`, `anota`, `proj`, `novo`, `sync` e `config get` (este último é usado pela skill para achar o vault)
- [ ] `update`: autoatualização pelo GitHub Releases + `versao_modelos` na configuração para oferecer só os modelos que mudaram
- [ ] `migrate`: lê `~/.config/segundo-cerebro/config`, cria o `config.toml`, troca a linha do rc e remove os arquivos antigos de `~/.claude`
- [ ] `uninstall`
- [ ] Testes de unidade + integração num HOME temporário, portando os 38 testes da v1

**Pronto quando:** os 38 cenários da v1 passam contra a CLI, e o `doctor` acusa cada um dos 11 problemas num ambiente montado com o defeito.

## Épico 3: plugin do Claude Code e marketplace

Duração: 3 a 4 dias. Entrega: hook e `/registrar` instalados com dois comandos, e atualizados pelo próprio Claude Code.

Um plugin é uma pasta com um manifesto em `.claude-plugin/plugin.json` e seus componentes (skills, hooks, agentes, servidores MCP). Um marketplace é um repositório com `.claude-plugin/marketplace.json` listando os plugins ([documentação](https://code.claude.com/docs/en/plugins)). O próprio repositório do projeto pode ser o marketplace.

`plugin/hooks/hooks.json`, sem quebrar a sessão se a CLI não estiver instalada:

```json
{
  "hooks": {
    "SessionStart": [{
      "matcher": "startup|resume|clear|compact",
      "hooks": [{ "type": "command",
                  "command": "command -v rastro >/dev/null && rastro hook recall || true" }]
    }]
  }
}
```

`.claude-plugin/marketplace.json` na raiz do repositório:

```json
{
  "name": "rastro",
  "owner": { "name": "Guilherme Braga" },
  "plugins": [{ "name": "rastro", "source": "./plugin",
                "description": "Memória de projeto entre sessões no seu vault do Obsidian" }]
}
```

Tarefas:

- [ ] Criar `plugin/` com o manifesto (`name`, `version`, `description`), o `hooks.json` e a skill `registrar`
- [ ] Trocar o caminho fixo do vault na skill por `rastro config get vault` (novo subcomando da CLI)
- [ ] Adicionar a skill `retomar` ("onde eu parei?" sob demanda) e manter as descrições curtas: o nome e a descrição de cada skill ocupam contexto em toda sessão
- [ ] Criar o `marketplace.json`. O nome da entrada e o `name` do `plugin.json` precisam ser iguais, senão a instalação falha ([guia do marketplace](https://code.claude.com/docs/en/plugin-marketplaces))
- [ ] Desenvolver com `claude --plugin-dir ./plugin` e validar com `claude plugin validate .` no CI
- [ ] No `rastro init`, se o Claude Code existir, rodar `claude plugin marketplace add engguilhermebraga/rastro` e `claude plugin install rastro@rastro`
- [ ] No `migrate`, remover o hook copiado pela v1 em `~/.claude` para o contexto não entrar duas vezes

**Pronto quando:** numa máquina limpa, os dois comandos instalam o plugin, `claude plugin list` mostra ele ativo, e `/rastro:registrar` funciona.

Para a Fase 2: submeter o plugin ao diretório da Anthropic, para aparecer na aba Discover do `/plugin`.

## Épico 4: macOS, WSL e zsh

Duração: 3 a 4 dias. Com a lógica em Go, os problemas de `sed` e `date` da v1 somem; sobram as diferenças de cada sistema listadas abaixo.

| Ponto | Linux | macOS | WSL (Windows) |
| --- | --- | --- | --- |
| Abrir o Obsidian (`obsidian://`) | `xdg-open` | `open` | `wslview` ou `cmd.exe /c start` |
| Onde fica o vault | Qualquer pasta | Qualquer pasta | No disco do Windows (`/mnt/c/…`), para o Obsidian do Windows abrir |
| Instalação | `install.sh` | `install.sh` ou Homebrew | `install.sh` dentro do WSL |
| Shell padrão | bash | zsh | bash |

Tarefas:

- [ ] Abrir o Obsidian com o comando certo para cada sistema, detectando WSL por `/proc/version`
- [ ] Datas e dias da semana em português por uma tabela própria (o Go não traduz nomes de dias e meses)
- [ ] `shell-init zsh` testado com `zsh -i -c` no CI
- [ ] Tap do Homebrew gerado pelo GoReleaser (`brew install engguilhermebraga/tap/rastro`)
- [ ] `doctor` no WSL: avisar se o vault está fora de `/mnt/` (o Obsidian do Windows não enxerga) e se o Git converte finais de linha (`core.autocrlf`)
- [ ] Guia de instalação por sistema em `docs/`

**Pronto quando:** `init`, `dia`, `anota`, `proj` e `hook recall` passam nos testes de integração em Ubuntu e macOS no CI, e uma instalação manual no WSL foi verificada seguindo o guia.

Windows nativo (sem WSL) fica para a Fase 2.

## Épico 5: testes, CI e releases

Duração: 3 a 4 dias, em paralelo com o fim do Épico 2. Entrega: cada tag `v*` gera binários, checksums, changelog e a fórmula do Homebrew sem trabalho manual.

**CI em todo PR** (Ubuntu e macOS):

1. `go vet` e `golangci-lint`
2. `go test -race -cover`, falhando se a cobertura do núcleo (`internal/`) ficar abaixo de 70%
3. Testes de integração num HOME temporário, com o `claude` simulado (os 38 cenários da v1)
4. ShellCheck no `install.sh`
5. Validação do `plugin.json` e do `marketplace.json`: com `claude plugin validate`, se o Claude Code instalar no runner; senão, por um JSON Schema

**Release a cada tag:**

- [ ] GoReleaser compilando Linux e macOS (amd64 e arm64), com `checksums.txt` e o changelog gerado dos commits
- [ ] Commits no padrão Conventional Commits (`feat:`, `fix:`, …) para o changelog e a versão semântica saírem certos
- [ ] Fórmula do Homebrew publicada num repositório `homebrew-tap`
- [ ] Opcional: assinar os artefatos com cosign (sem chave, pelo OIDC do GitHub)

**Instalador de uma linha** (`install.sh`):

- [ ] Detecta sistema e arquitetura, baixa a última release e confere o SHA-256 antes de instalar
- [ ] Instala em `~/.local/bin` sem `sudo` e termina indicando `rastro init`
- [ ] Um job de CI roda o instalador num container limpo contra os artefatos da própria build (teste de fumaça)

**Higiene do repositório:**

- [ ] Dependabot para módulos Go e GitHub Actions
- [ ] `SECURITY.md` (como reportar uma falha) e modelos de issue (bug, ideia)

**Pronto quando:** `git tag v2.0.0 && git push --tags` publica a release completa, e `curl -fsSL …/install.sh | sh` funciona numa máquina limpa.

## Cronograma

_[gráfico/diagrama no Doc original]_

O Épico 5 começa em paralelo com o fim do Épico 2, e as semanas de Natal e Ano-novo ficaram com os épicos menores (3 e 4). Com a curva do Go, o mesmo plano pode esticar para 8 semanas sem mudar a ordem.

## Fluxo de Git e automação

O padrão recomendado é o **GitHub Flow**: a `main` está sempre estável, cada issue tem um branch curto, e tudo entra por PR com o CI verde e squash merge. O Claude **não** faz push automático de código a cada resposta. Ele entrega por comando (`/entregar`), e hooks e regras bloqueiam os erros perigosos.

Por que não fazer push automático, como no vault:

- Código pela metade, com teste quebrado, iria para o GitHub e dispararia o CI à toa
- O histórico vira uma sequência de commits sem sentido ("wip", "wip 2"), difícil de revisar e de reverter
- Um segredo colado por engano sairia da sua máquina antes de qualquer revisão
- No vault, faz sentido: são notas pessoais num repositório privado, sem CI nem revisão

**As cinco camadas** (da mais forte para a mais leve):

| Camada | Onde fica | O que garante |
| --- | --- | --- |
| 1. Regras da `main` no GitHub (ruleset) | Settings → Rules → Rulesets | PR obrigatório, CI verde para fazer merge, histórico linear e sem force-push. É a única barreira que nem você nem o Claude contornam |
| 2. Git hooks locais com `lefthook` | `lefthook.yml` versionado | `pre-commit`: gofmt e golangci-lint; `commit-msg`: Conventional Commits; `pre-push`: `go test -short ./...`. Valem para qualquer pessoa, com ou sem Claude |
| 3. Permissões do Claude Code | `.claude/settings.json` do projeto | Nega `git push --force`, `git push -f` e `git reset --hard` |
| 4. Hooks do Claude Code | `.claude/settings.json` + `.claude/hooks/guarda-git.sh` | Bloqueia commit e push estando na `main`, e commit com testes falhando, explicando ao Claude o que fazer |
| 5. Skill `/entregar` | `.claude/skills/entregar/SKILL.md` | Branch → commit convencional → push do branch → PR → acompanhar o CI, com um comando |

A documentação avisa que o filtro `if` dos hooks é de melhor esforço, e que para negar algo de forma garantida o certo são as permissões ([hooks](https://code.claude.com/docs/en/hooks)). Por isso as camadas 1 e 3 existem além da 4.

**Nomes e mensagens:**

- Branch: `<tipo>/<nº da issue>-<assunto>`, como `feat/12-doctor`, `fix/18-wsl-obsidian` ou `ci/20-matriz-macos`
- Commits e título do PR: Conventional Commits em português, como `feat: comando doctor com 11 verificações`
- Corpo do PR com `Closes #12`: a issue fecha sozinha no merge
- Release: tag `vX.Y.Z` na `main`, que dispara o GoReleaser

**`.claude/settings.json` do projeto** (versionado, vale para quem clonar):

```json
{
  "permissions": {
    "deny": ["Bash(git push --force *)", "Bash(git push -f *)", "Bash(git reset --hard *)"]
  },
  "hooks": {
    "PreToolUse": [{
      "matcher": "Bash",
      "hooks": [
        { "type": "command", "if": "Bash(git commit *)",
          "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/guarda-git.sh commit" },
        { "type": "command", "if": "Bash(git push *)",
          "command": "${CLAUDE_PROJECT_DIR}/.claude/hooks/guarda-git.sh push" }
      ]
    }]
  }
}
```

**`.claude/hooks/guarda-git.sh`** (o código de saída 2 bloqueia o comando, e a mensagem vai para o Claude):

```bash
#!/usr/bin/env bash
cd "$CLAUDE_PROJECT_DIR" || exit 0
if [ "$(git branch --show-current)" = "main" ]; then
  echo "Bloqueado: você está na main. Crie um branch: git switch -c feat/<issue>-<assunto>" >&2
  exit 2
fi
if [ "$1" = "commit" ] && ! go test -short ./... >/dev/null 2>&1; then
  echo "Bloqueado: os testes falharam. Rode go test ./... e corrija antes do commit." >&2
  exit 2
fi
exit 0
```

**O que a skill `/entregar` faz, nesta ordem:**

1. Se estiver na `main`, cria o branch pelo padrão de nomes, a partir da issue em andamento
2. Roda os testes e para se falharem
3. Mostra o `git diff --stat` e faz o commit com mensagem convencional
4. `git push -u origin <branch>`
5. `gh pr create` com título convencional e `Closes #N` no corpo
6. `gh pr checks --watch` e informa o resultado com o link do PR
7. Nunca faz merge sem você pedir, e nunca faz push na `main`

Tarefas (entram no Épico 1):

- [ ] Criar o ruleset da `main`: PR obrigatório, status check do CI obrigatório, histórico linear, bloquear force-push e permitir só squash merge
- [ ] Instalar o `lefthook` e versionar o `lefthook.yml` com os três hooks
- [ ] Versionar o `.claude/settings.json`, o `guarda-git.sh` (com permissão de execução) e a skill `entregar`
- [ ] Validar o CI com Conventional Commits no título do PR

Para a Fase 2: transformar essas guardas de Git num recurso do próprio produto, incluído no plugin.

## Como executar com o Claude Code

Use o mesmo fluxo do agendamento-api: **uma issue = um branch = uma conversa**, com os 38 testes da v1 servindo de especificação de aceite.

**Antes da primeira sessão** (no terminal):

1. Exporte este plano em Markdown (menu do documento) e salve como `docs/plano-fase-1.md` no repositório: o Claude Code não lê documentos do claude.ai
2. `cd ~/projetos/claude-segundo-cerebro && git switch main && git pull`
3. `git tag v1.0.0 && git push --tags`
4. `novo-projeto claude-segundo-cerebro`: como a pasta já existe, ele só cria a nota no vault e abre o Claude

**Primeira sessão** (dentro do Claude):

1. `!git switch -c chore/1-preparar-claude` (o `!` roda o comando direto no terminal)
2. `/init` e depois o prompt de partida abaixo
3. Peça: "Crie o `.claude/settings.json`, o `.claude/hooks/guarda-git.sh` e a skill `.claude/skills/entregar/SKILL.md` conforme a seção Fluxo de Git de `docs/plano-fase-1.md`"
4. Saia e entre de novo, rode `/hooks` para conferir, e teste: peça um commit estando na `main`, e ele precisa ser bloqueado
5. `/registrar` e depois `/entregar`, que abre o primeiro PR
6. Fora do Claude, no GitHub: criar o ruleset da `main` (Settings → Rules → Rulesets)

**Toda sessão depois:**

1. `cproj` e pergunte "qual é a próxima issue?"
2. `!git switch main && git pull`, depois `!git switch -c feat/<nº>-<assunto>`
3. `/plan` com o prompt do épico, testes primeiro, depois a implementação
4. `/diff` → `/code-review` (e `/security-review` no `install.sh`, no merge do `settings.json` e na autoatualização)
5. `/registrar` → `/entregar`
6. Com o CI verde: "faz o merge com squash e volta para a main atualizada", depois `/clear`

**Prompt de partida** (uma vez, na pasta nova):

> Leia docs/plano-fase-1.md e o código atual deste repositório, que é a v1. Crie o CLAUDE.md do projeto com: CLI em Go com cobra, estrutura `cmd/` + `internal/`, testes antes do código, commits Conventional Commits em português, mensagens ao usuário em pt-BR num arquivo próprio. Estou aprendendo Go: explique em 1 ou 2 linhas cada idioma novo que usar.

**Prompts por épico** (cada um vira várias sessões, uma por issue):

| Épico | Prompt para colar depois de `/plan` |
| --- | --- |
| 2 · esqueleto | Crie o esqueleto da CLI com cobra: comando raiz, `--version` injetada no build e o subcomando `hook recall` portando o `cerebro-recall.sh` da v1, com teste comparando a saída contra uma nota de exemplo. |
| 2 · init | Implemente `rastro init` com as opções do `install.sh` da v1: idempotente, sem sobrescrever arquivos e com backup antes de alterar o `settings.json`. Porte os testes de instalação e idempotência primeiro. |
| 2 · doctor | Implemente `rastro doctor` com as 11 verificações do plano. Cada verificação é uma função testável que devolve ok, aviso ou erro e o comando que corrige. Crie um teste por verificação montando o ambiente com o defeito. |
| 2 · migrate | Implemente `rastro migrate` para converter a v1 e prove com um teste que instala a v1 num HOME temporário, migra e confere que nenhuma nota mudou. |
| 3 · plugin | Crie a pasta `plugin/` e o `marketplace.json` conforme o plano, troque o caminho fixo do vault na skill por `rastro config get vault` e adicione `claude plugin validate .` ao CI. |
| 4 · plataformas | Isole tudo que depende do sistema (abrir o Obsidian, detectar WSL, rc do shell) num pacote `platform` com testes por sistema, e adicione o macOS e o zsh à matriz do CI. |
| 5 · release | Configure o GoReleaser (Linux e macOS, amd64 e arm64, checksums, tap do Homebrew) e escreva o `install.sh` que confere o SHA-256. Adicione um job de fumaça que instala num container limpo. |

## Riscos e mitigação

O maior risco é o escopo crescer: tudo o que não está nos critérios de pronto vira issue na milestone da Fase 2, e não tarefa desta.

| Risco | Efeito | Mitigação |
| --- | --- | --- |
| Escopo crescer (plugin do Obsidian, busca semântica) | A v2 nunca sai | Lista "fora do escopo" no topo; ideias novas vão para a milestone da Fase 2 |
| Curva de aprendizado do Go | O Épico 2 passa de 2 semanas | Começar pelo `hook recall`, que é pequeno; pedir ao Claude que explique cada idioma; aceitar até 8 semanas no total |
| Mudanças no formato de plugins e hooks do Claude Code | O plugin para de carregar | Usar só o básico (SessionStart e skills), validar no CI e checar a versão mínima no `doctor` |
| Migração estragar a instalação de alguém | Perda de confiança | Backup antes de tudo, teste automatizado de migração e nunca tocar nas notas |
| Nome indisponível ou conflito de marca | Renomear de novo depois | Conferir GitHub, domínio e Homebrew antes do `gh repo rename`; nada de "Claude" no nome |
| Hook imprimir contexto demais | Custo e respostas piores | Limite de 60 linhas com teste |
| Depender de um só fornecedor de IA | Produto preso ao Claude Code | A lógica fica na CLI, e o plugin só a chama; suporte a `AGENTS.md` na Fase 2 |
| WSL com o vault no disco do Windows | Git lento e finais de linha trocados | Documentar no guia e avisar no `doctor` |
