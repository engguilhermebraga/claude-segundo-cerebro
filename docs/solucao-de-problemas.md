# Solução de problemas

| Sintoma | Causa provável | Solução |
|---|---|---|
| `atalhos: comando não encontrado` | O terminal ainda não carregou os atalhos | `source ~/.bashrc`, ou abra um terminal novo |
| `Not logged in · Please run /login` | Sessão do Claude Code expirada | Dentro do Claude: `/login` |
| O Claude não mostra o contexto do projeto | O nome da pasta é diferente do nome da nota, ou o hook não está ativo | Confira se `~/projetos/X` tem a nota `Projetos/X.md`. Rode `/hooks` e procure `cerebro-recall` |
| Teste manual do contexto | — | `cd ~/projetos/X && CLAUDE_PROJECT_DIR=$PWD bash ~/.claude/hooks/cerebro-recall.sh` |
| `/registrar` não aparece | Skill não instalada | Rode `/skills` e procure `registrar`. Se não estiver lá, rode `./install.sh` de novo |
| O push do vault falha | O vault não tem remote, ou falta a chave SSH | `git -C <vault> remote -v`. Para criar um remote: `gh repo create meu-cerebro --private --source=<vault> --push` |
| `rejected (fetch first)` | O repositório no GitHub foi criado com README | `git pull origin main --no-rebase --allow-unrelated-histories --no-edit && git push` |
| `src refspec main does not match any` | O branch local se chama `master` | `git branch -M main` |
| `PreToolUse hook failed: python: not found` | Algum outro hook chama `python` (não é deste projeto) | `sudo apt install python-is-python3`, ou troque `python` por `python3` no hook |
| O Obsidian não abre no `bom-dia` | O protocolo `obsidian://` não está registrado (ex.: AppImage) | Abra o Obsidian manualmente. O resto funciona normalmente |
| Pasta vazia não aparece no GitHub | O Git não versiona pastas vazias | Crie uma nota ou um `.gitkeep` dentro dela |
| Quero voltar uma nota antiga | — | `git -C <vault> log --oneline -- "Projetos/X.md"` e depois `git -C <vault> restore --source=HASH "Projetos/X.md"` |

Não achou o seu caso? Abra uma issue com a saída de `bash tests/run-tests.sh` e de `claude --version`.
