# ADR 002: o projeto se chama `rastro`

- **Status:** aceito
- **Data:** 2026-11-29
- **Issue:** #7

## Contexto

O nome `claude-segundo-cerebro` tem "Claude" (marca de terceiros) e é longo para digitar no terminal.
Na v2, o binário, o plugin do Claude Code e o repositório passam a ter o mesmo nome, e as skills do plugin
ganham o nome como prefixo (`/<nome>:registrar`). Os critérios do plano da Fase 1: curto, fácil de digitar,
sem "Claude", livre no GitHub e no Homebrew e com um domínio disponível.

## Decisão

O projeto se chama **`rastro`**: binário `rastro`, plugin `rastro@rastro`, repositório
`engguilhermebraga/rastro` e skill `/rastro:registrar`. O nome é o caminho que você deixa: cada sessão
registra onde parou, e a próxima continua dali.

## Alternativas (verificadas em 2026-11-29)

| Nome | Homebrew | Domínio | GitHub | Por que não |
| --- | --- | --- | --- | --- |
| **rastro** | livre | `rastro.sh` sem DNS; `.dev`, `.app` e `.com.br` ocupados | só repositórios pequenos (até 14★) | escolhido |
| trilha | livre | `trilha.sh` sem DNS | organização vazia | some na busca: "trilha" aparece em 24 mil repositórios (trilhas de cursos) |
| handoff | livre | todos os testados ocupados | — | genérico demais |
| cerebro | cask ocupado | todos os testados ocupados | projetos com 8,5k★ e 5,6k★ | colisão direta |

## Consequências

- Existe um plugin do Claude Code pequeno chamado `rastro` (`userKael/rastro`, 1★). Plugins são identificados
  por `nome@marketplace`, então não há conflito de instalação, só de busca.
- `rastro.sh` ainda precisa ser confirmado e registrado num registrador (a verificação foi só por DNS).
- Os scripts da v1 continuam com o nome antigo, inclusive o marcador `# >>> claude-segundo-cerebro >>>` no rc:
  é o que o `rastro migrate` usa para achar uma instalação v1.
- O GitHub redireciona o endereço antigo depois de `gh repo rename rastro`; a pasta local e a nota do vault
  são renomeadas à mão, senão o hook de recall não acha o contexto do projeto.
