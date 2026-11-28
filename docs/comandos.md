# Comandos

## Atalhos de terminal

| Comando | O que faz |
|---|---|
| `bom-dia` | Puxa o vault, cria a nota do dia, abre o Obsidian e abre o Claude, que lê seus objetivos e o que ficou pendente e propõe até 3 prioridades. Na segunda-feira, também cria a nota da semana |
| `anota "texto"` | Acrescenta `- HH:MM texto` na "Caixa de entrada" da nota de hoje |
| `boa-noite` | O Claude marca o que foi feito, resume o dia, processa a caixa de entrada e lista o "Amanhã". Depois sincroniza |
| `novo-projeto nome` | Cria `$PROJETOS/nome` com git e `Projetos/nome.md` a partir do modelo, e abre o Claude |
| `cproj [pasta]` | Abre o Claude no projeto com acesso ao vault e pede um resumo do contexto. Ao sair, sincroniza |
| `ccont` | `claude -c` com acesso ao vault, e sincroniza ao sair |
| `registrar [obs]` | Retoma a última conversa do projeto e roda `/registrar` |
| `cerebro [args]` | Abre o Claude dentro do vault |
| `cerebro-push` | `git add`, `commit` e `push` do vault |
| `cerebro-pull` | `git pull` do vault |
| `atalhos` | Lista os comandos |

### Git (qualquer repositório)

| Atalho | Equivale a |
|---|---|
| `gst` | `git status -sb` |
| `gadd` | `git add -A` |
| `gcm mensagem` | `git commit -m "mensagem"` |
| `gps` / `gpl` | `git push` / `git pull` |
| `gsave mensagem` | `git add -A && git commit -m "mensagem" && git push` |
| `glg` | `git log --oneline --graph -15` |
| `gdf` | `git diff` |

## Dentro do Claude Code

### Do projeto

| Comando | O que faz |
|---|---|
| `/registrar [obs]` | Atualiza `Projetos/<nome>.md` (tarefas, status, decisões, handoff), a Daily de hoje, e envia o vault |

### Nativos mais úteis com este fluxo

| Comando | Quando usar |
|---|---|
| `/init` | Criar o `CLAUDE.md` de um projeto de código |
| `/memory` | Editar os arquivos `CLAUDE.md` |
| `/plan descrição` | Planejar sem alterar nada |
| `/diff` | Ver tudo o que mudou |
| `/code-review` | Revisar o código alterado |
| `/security-review` | Procurar falhas de segurança no branch |
| `/clear` | Começar outra tarefa com contexto limpo |
| `/compact [foco]` | Resumir uma conversa longa |
| `/rewind` | Voltar a conversa e/ou o código |
| `/skills` | Ver as skills disponíveis (deve listar `registrar`) |
| `/hooks` | Conferir os hooks (`cerebro-recall`, `pull`, `commit`) |
| `/doctor` | Diagnosticar problemas de configuração |

Lista oficial: https://code.claude.com/docs/en/commands
