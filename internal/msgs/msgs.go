// Package msgs reúne todos os textos que a CLI mostra ao usuário, em português do Brasil.
// Nenhum outro pacote escreve texto para o usuário direto no código: assim a tradução
// (Fase 2) mexe só neste arquivo.
package msgs

// Comando raiz.
const (
	RootCurto = "memória de projeto para o Claude Code"
	RootLongo = "O rastro dá memória ao Claude Code: guarda num vault do Obsidian onde você parou em cada projeto."
)

// Opções e comando de ajuda.
const (
	FlagAjuda    = "mostra esta ajuda"
	FlagVersao   = "mostra a versão do rastro"
	AjudaUso     = "help [comando]"
	AjudaCurto   = "mostra a ajuda de um comando"
	AjudaLongo   = "Mostra a ajuda de qualquer comando. Exemplo: rastro help init."
	ModeloVersao = "rastro {{.Version}}\n"
)

// ModeloUso é o modelo (text/template do cobra) da ajuda, no lugar do padrão em inglês.
const ModeloUso = `Uso:
  {{.CommandPath}}{{if .HasAvailableSubCommands}} [comando]{{end}}{{if .HasAvailableFlags}} [opções]{{end}}{{if .HasAvailableSubCommands}}

Comandos:{{range .Commands}}{{if (or .IsAvailableCommand (eq .Name "help"))}}
  {{rpad .Name .NamePadding }} {{.Short}}{{end}}{{end}}{{end}}{{if .HasAvailableLocalFlags}}

Opções:
{{.LocalFlags.FlagUsages | trimTrailingWhitespaces}}{{end}}{{if .HasAvailableSubCommands}}

Use "{{.CommandPath}} [comando] --help" para saber mais sobre um comando.{{end}}
`

// Erros. Os %s/%q são preenchidos com fmt.Sprintf.
const (
	ErroComandoDesconhecido = "comando desconhecido %q"
	ErroOpcaoDesconhecida   = "opção desconhecida: %s"
	ErroOpcaoInvalida       = "opção inválida: %s"
	DicaAjuda               = "Veja os comandos com: rastro --help"
)
