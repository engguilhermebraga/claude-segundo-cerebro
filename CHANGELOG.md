# Changelog

## [1.0.0] - 2026-11-28

### Adicionado
- Instalador idempotente (`install.sh`) com as opções `--vault`, `--projetos`, `--nome`, `--github` e `--yes`
- Desinstalador (`uninstall.sh`) que preserva o vault
- Vault inicial: `CLAUDE.md`, `INDEX.md`, `Objetivos.md`, modelos (Daily, Projeto, Referência, Ideia, Semana, Mês) e manual
- Hooks do vault: `git pull` ao abrir e `commit + push` ao fim de cada resposta
- Hook global de recall (`SessionStart`) com o handoff do projeto
- Skill `/registrar` para consolidar a sessão no cérebro
- Atalhos de terminal: `bom-dia`, `anota`, `boa-noite`, `cproj`, `ccont`, `novo-projeto`, `registrar` e atalhos de Git
- 38 testes de ponta a ponta e CI com ShellCheck
