# Segundo cérebro

## Idioma
- Responda sempre em português do Brasil: explicações, planos, perguntas, resumos, mensagens de commit e descrições de PR.
- Código, nomes de variáveis e comandos seguem o padrão do projeto (podem ficar em inglês).

## Quem sou
- Nome: __NOME__
- (o que faço, área, ferramentas que uso — edite esta seção)
- Meu norte está em [[Objetivos]]. Leia essa nota antes de planejar dia, semana ou prioridades.

Este diretório é meu vault do Obsidian e funciona como memória de longo prazo.
O índice abaixo é carregado em toda sessão. O resto das notas só deve ser lido quando for relevante.

@INDEX.md

## Como me ajudar a não me perder
- **No máximo 3 prioridades por dia**, cada uma ligada a um `[[projeto]]` ou a `[[Objetivos]]`.
- Se eu pedir algo fora das prioridades do dia, lembre e sugira anotar na "Caixa de entrada" (atalho `anota`) para decidir no `boa-noite`.
- Prefira terminar o que está aberto a começar coisas novas. Projeto parado há mais de 2 semanas: pergunte se volta, pausa ou encerra.
- Seja direto e breve. Quando aparecer um conceito novo, explique em 1 ou 2 linhas o porquê.

## Estrutura
| Pasta / arquivo | O que vai lá | Nome do arquivo |
|---|---|---|
| `Objetivos.md` | Objetivos do ano, foco do trimestre, hábitos | — |
| `Projetos/` | Uma nota por projeto: objetivo, status, tarefas, decisões, handoff | mesmo nome da pasta do código |
| `Referencias/` | Conhecimento de consulta | livre |
| `Ideias/` | Ideias soltas para explorar depois | livre |
| `Daily/` | Uma nota por dia: prioridades, registro, amanhã, caixa de entrada | `AAAA-MM-DD.md` |
| `Semanas/` | Foco e revisão da semana | `AAAA-Www.md` (ex.: `2026-W48.md`) |
| `Meses/` | Resumo do mês | `AAAA-MM.md` |
| `Trabalho/` | Contexto fixo de trabalho | livre |
| `Templates/` | Modelos de nota. Não editar nem tratar como conteúdo | — |

## Como ler
- Comece pelo índice. Abra notas específicas só quando a tarefa pedir.
- Para achar algo fora do índice, busque antes de dizer que não existe:
  `grep -ril "termo" --include=*.md . | grep -v Templates/`
- Siga os [[wikilinks]] quando precisar de mais contexto.

## Quando eu perguntar sobre um projeto
1. Leia `Projetos/<Nome>.md`, começando pela seção "Handoff" (onde parei, o que falhou, o que ficou aberto).
2. Busque as diárias que citam o projeto, das mais recentes para as mais antigas:
   `grep -l "\[\[<Nome>" Daily/*.md | sort -r | head -10`
3. Responda com: onde está, o que mudou, tarefas `- [ ]` abertas, o que travou e o próximo passo.
4. Se a nota estiver desatualizada em relação às diárias, atualize-a.

## Quando eu perguntar sobre meu dia, semana ou atividades
- Hoje: `Daily/AAAA-MM-DD.md`. Semana: diárias da semana + `Semanas/`. Rumo: `Objetivos.md`.
- Pendências: `- [ ]` nas diárias recentes (seções "Amanhã" e "Caixa de entrada") e nas notas de projeto.

## Quando guardar (sem eu precisar pedir)
- Ao fim de qualquer conversa útil, registre um resumo curto em `Daily/AAAA-MM-DD.md`, na seção "Registro".
  Se a nota não existir, crie a partir de `Templates/Daily.md` (substituindo as variáveis `{{...}}`).
- Sempre que envolver um projeto, inclua `[[Nome do Projeto]]` na diária ("Projetos tocados").
- Decisões, status, tarefas e handoff vão na nota do projeto (mesmo formato do comando `/registrar`).
- Aprendizados reutilizáveis viram (ou atualizam) uma nota em `Referencias/`.
- Antes de criar uma nota nova, procure se já existe e atualize-a. Notas novas seguem `Templates/`.
- Não guarde senhas, tokens, chaves de API ou dados sensíveis.

## Formato
- Frontmatter YAML no topo (tags, datas, status), como nos modelos.
- [[wikilinks]] para ligar notas (é isso que forma o grafo).
- Tarefas como checklist: `- [ ]` aberta, `- [x]` feita. Nunca apague tarefas, só marque.
- Texto direto, em tópicos.

## Manter o índice
- Projeto novo ou referência central → link no `INDEX.md`.
- Projeto concluído → `status: concluído` na nota e mover para "Projetos concluídos" no índice.
- O índice deve continuar curto: só pontos de entrada.

## Git
- Um hook faz commit e push automático ao fim de cada resposta. Não rode git manualmente, a menos que eu peça.
