# Contribuindo

Obrigado pelo interesse! Este projeto é pequeno de propósito: scripts Bash legíveis e notas Markdown.

## Como contribuir
1. Faça um fork e crie um branch: `git switch -c melhoria/minha-ideia`
2. Faça a mudança, mantendo o estilo dos scripts existentes
3. Rode os testes: `bash tests/run-tests.sh`
4. Se tiver o ShellCheck: `shellcheck install.sh uninstall.sh shell/cerebro.sh claude/hooks/*.sh`
5. Abra um Pull Request explicando o problema e a solução

## Princípios
- **Não destrutivo:** nunca sobrescrever notas ou configurações do usuário sem backup.
- **Idempotente:** rodar o instalador duas vezes deve dar o mesmo resultado.
- **Contexto enxuto:** o hook de recall deve imprimir só o essencial.
- **Português primeiro:** a interface e as notas são em português do Brasil.

## Ideias
Veja o Roadmap no README. Suporte a macOS e zsh são as contribuições mais bem-vindas.
