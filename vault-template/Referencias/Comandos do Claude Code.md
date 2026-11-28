---
tags: [referencia]
fonte: https://code.claude.com/docs/en/commands
---

# Comandos do Claude Code

> [!tip] Digite `/` dentro do Claude para ver todos os comandos. Os daqui são os mais úteis no dia a dia com projetos de código, Git e o segundo cérebro.

## Começar um projeto
| Comando | Quando usar |
|---|---|
| `/init` | Primeira vez num repositório: cria o `CLAUDE.md` do projeto (stack, como rodar, convenções) |
| `/memory` | Editar o CLAUDE.md, seja do projeto ou do cérebro |
| `/add-dir caminho` | Dar acesso a outra pasta na sessão (ex.: o vault). O `cproj` já faz isso |
| `/login` | Quando aparecer "Not logged in" |
| `/status` | Ver versão, modelo e conta |
| `/model` | Trocar o modelo (mais forte para planejar, mais rápido para tarefas simples) |

## Planejar antes de mexer
| Comando | Quando usar |
|---|---|
| `/plan descrição` | Entra no modo plano: o Claude analisa e propõe, sem alterar nada. Ex.: `/plan mover o segredo JWT para variável de ambiente` |
| `Shift+Tab` | Alterna o modo: manual → aceitar edições → plano |

## Durante o trabalho
| Comando | Quando usar |
|---|---|
| `/context` | Ver quanto da memória da conversa já foi usado |
| `/compact foco` | Conversa longa: resume mantendo o foco. Ex.: `/compact foco na paginação` |
| `/clear` | Terminou uma melhoria e vai começar outra: contexto limpo |
| `/btw pergunta` | Pergunta rápida que não entra na conversa. Ex.: `/btw o que é Pageable?` |
| `/rewind` (ou `Esc Esc`) | Desfazer: volta a conversa e/ou o código a um ponto anterior |
| `/resume` | Retomar uma conversa antiga (ou `ccont` no terminal) |
| `/tasks` | Ver o que está rodando em segundo plano (testes, subagentes) |

## Revisar código antes do commit
| Comando | Quando usar |
|---|---|
| `/diff` | Ver tudo o que mudou, inclusive o que o Claude editou |
| `/code-review` (ou `/review`) | Revisão do diff atual: bugs, casos esquecidos. Ex.: `/review high` |
| `/security-review` | Procura falhas de segurança nas mudanças do branch (JWT, auth, injeção). Precisa estar num branch, não na main |
| `/simplify` | Limpa e simplifica o código alterado |

## Configuração e problemas
| Comando | Quando usar |
|---|---|
| `/permissions` | Liberar comandos frequentes sem perguntar (ex.: `./mvnw test`, `git status`) |
| `/hooks` | Conferir os hooks (pull e commit automático do cérebro) |
| `/config` | Tema, modelo padrão, preferências |
| `/doctor` | Algo estranho na instalação ou no CLAUDE.md: diagnostica e sugere correção |
| `/usage` | Custo da sessão e limites do plano |
| `/mcp` | Conectar ferramentas externas (MCP) |

## Sair e guardar
| Comando | Quando usar |
|---|---|
| `/copy` | Copiar a última resposta |
| `/export arquivo.txt` | Salvar a conversa inteira em texto |
| `/exit` | Sair. Com `cproj` e `boa-noite`, o cérebro sobe sozinho |

## Teclas que mais uso
`Esc` interrompe · `Esc Esc` volta atrás · `@arquivo` cita um arquivo · `!comando` roda no terminal · `Ctrl+R` busca no histórico

## Ligado a
- [[Manual do Segundo Cerebro]]
