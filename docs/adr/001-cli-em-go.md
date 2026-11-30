# ADR 001: a v2 é uma CLI em Go

- **Status:** aceito
- **Data:** 2026-11-30
- **Issue:** #8

## Contexto

A v1 é escrita em Bash e só funciona bem no Linux:

- **macOS:** `sed -i` e `date` são as versões BSD, com outras opções, e o shell padrão é o zsh.
- **Dependência escondida:** o merge do `~/.claude/settings.json` usa `python3`. Ele quebra onde só existe
  `python` ou onde não há Python.
- **Crescimento:** a v2 traz `doctor`, `status`, `update` e `migrate`. Em Bash, cada um vira um script difícil de
  testar além dos testes de ponta a ponta.
- **Aceite:** os 38 cenários de `tests/run-tests.sh` continuam sendo a especificação do que a v2 precisa fazer.

O hook `SessionStart` roda em toda sessão do Claude, então o tempo dele importa. Medição da v1 em 2026-11-30
(Linux, 11 execuções, mediana):

| Etapa | Tempo |
| --- | --- |
| Hook completo | 2.577 ms |
| Só montar o contexto (sem o `git pull` do vault) | 17 ms |
| `bash` vazio, como referência | 4 ms |

O tempo está quase todo no `git pull` pela rede, não no Bash. Trocar de linguagem não resolve isso.

## Decisão

Reescrever o núcleo como uma CLI em Go:

- `cobra` para os subcomandos, com a estrutura `cmd/rastro/` e `internal/`.
- Um binário único, sem dependências, com os modelos do vault embutidos por `embed`.
- Testes antes do código e pelo menos 70% de cobertura em `internal/`.
- O plugin do Claude Code só chama a CLI e não tem lógica própria.

Os motivos são portabilidade (um binário por sistema, gerado por compilação cruzada), o fim da dependência de
`python3` (o Go lê e escreve JSON sem ajuda) e a testabilidade. A velocidade não é um motivo para escolher Go,
porque o Bash já monta o contexto em 17 ms e um "olá mundo" em Java 21 começa em 21 ms.

## Alternativas

| Opção | Por que não |
| --- | --- |
| Continuar em Bash | Não resolve o macOS nem o merge de JSON sem `python3`, e os testes de unidade ficam frágeis |
| Python | Depende do interpretador e da versão instalada na máquina do usuário, que é o mesmo problema de hoje |
| Rust | Resolveria tudo, mas a curva de aprendizado é maior e o projeto não precisa do que ela traz a mais |
| Java (stack do autor) | O início não é o problema (um "olá mundo" no Java 21 leva 21 ms). O problema é que o usuário precisa ter um Java instalado, o mesmo problema do Python. O GraalVM native-image gera um binário, mas não faz compilação cruzada: cada sistema precisa de uma máquina própria no CI |

## Consequências

- ➕ A compilação cruzada gera os binários de Linux, macOS e WSL (x86_64 e arm64), e o instalador de uma linha só
  baixa o binário certo.
- ➕ Cada atalho de terminal vira um subcomando testável, gerado por `rastro shell-init bash|zsh`.
- ➖ O autor está aprendendo Go. O plano prevê até 8 semanas em vez de 6.
- ➖ O Go não traduz nomes de dias e meses, então é preciso uma tabela própria em pt-BR.
- ➖ O CI e o lefthook ganham `gofmt`, `golangci-lint` e `go test -race -cover`. O ShellCheck fica enquanto houver
  scripts Bash.
- **Velocidade do hook:** o ganho real está no `git pull`, e não depende da linguagem. Fica como decisão de design
  do `rastro recall`: fazer o pull em segundo plano ou com um timeout menor que os 5 s de hoje.
- A v1 fica preservada na tag `v1.0.0`, e o `rastro migrate` acha uma instalação antiga pelo marcador do rc.
