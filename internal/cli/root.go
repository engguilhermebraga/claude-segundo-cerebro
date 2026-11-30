// Package cli monta os comandos do rastro com o cobra. Cada comando novo entra aqui;
// a lógica de cada um fica no seu pacote em internal/ (vault, recall, doctor...).
package cli

import (
	"errors"
	"fmt"
	"io"

	"github.com/spf13/cobra"
	"github.com/spf13/pflag"

	"github.com/engguilhermebraga/rastro/internal/msgs"
	"github.com/engguilhermebraga/rastro/internal/versao"
)

// novoRoot cria o comando raiz. Uma função que monta tudo do zero (em vez de uma variável
// global) deixa cada teste com um comando limpo.
func novoRoot() *cobra.Command {
	root := &cobra.Command{
		Use:     "rastro",
		Short:   msgs.RootCurto,
		Long:    msgs.RootLongo,
		Version: versao.Versao,
		// Os erros são impressos por Executar, em português; o cobra fica quieto.
		SilenceErrors: true,
		SilenceUsage:  true,
		// Sem subcomando, mostra a ajuda; qualquer argumento solto é um comando desconhecido.
		Args: func(cmd *cobra.Command, args []string) error {
			if len(args) > 0 {
				return fmt.Errorf(msgs.ErroComandoDesconhecido, args[0])
			}
			return nil
		},
		RunE: func(cmd *cobra.Command, args []string) error {
			return cmd.Help()
		},
	}

	// O cobra criaria estas opções com texto em inglês; criadas antes, ele usa as nossas.
	root.Flags().BoolP("help", "h", false, msgs.FlagAjuda)
	root.Flags().BoolP("version", "v", false, msgs.FlagVersao)
	root.SetVersionTemplate(msgs.ModeloVersao)
	root.SetUsageTemplate(msgs.ModeloUso)
	root.SetFlagErrorFunc(traduzErroDeOpcao)
	root.CompletionOptions.DisableDefaultCmd = true // o autocompletar vem depois, com o shell-init

	// O cobra só registra o comando help quando já existem outros subcomandos; registrar
	// aqui faz o `rastro help` funcionar desde o esqueleto.
	ajuda := &cobra.Command{
		Use:   msgs.AjudaUso,
		Short: msgs.AjudaCurto,
		Long:  msgs.AjudaLongo,
		RunE: func(cmd *cobra.Command, args []string) error {
			alvo, resto, err := root.Find(args)
			if err != nil || alvo == nil || len(resto) > 0 {
				return fmt.Errorf(msgs.ErroComandoDesconhecido, args[len(args)-1])
			}
			return alvo.Help()
		},
	}
	root.SetHelpCommand(ajuda)
	root.AddCommand(ajuda)
	return root
}

// traduzErroDeOpcao troca o erro em inglês do pflag por uma mensagem em português.
// errors.As verifica se o erro é de um tipo específico e, se for, preenche a variável.
func traduzErroDeOpcao(_ *cobra.Command, err error) error {
	var naoExiste *pflag.NotExistError
	if errors.As(err, &naoExiste) {
		// Numa opção curta (-x, ou -x dentro de um grupo como -xh), o pflag preenche o grupo.
		nome := "--" + naoExiste.GetSpecifiedName()
		if naoExiste.GetSpecifiedShortnames() != "" {
			nome = "-" + naoExiste.GetSpecifiedName()
		}
		return fmt.Errorf(msgs.ErroOpcaoDesconhecida, nome)
	}
	return fmt.Errorf(msgs.ErroOpcaoInvalida, err)
}

// Executar roda a CLI com os argumentos dados e devolve o código de saída do processo.
// Receber saida e erro como io.Writer (qualquer coisa onde se escreve) permite testar sem
// terminal: o main passa os.Stdout e os.Stderr, e os testes passam um bytes.Buffer.
func Executar(args []string, saida, erro io.Writer) int {
	root := novoRoot()
	root.SetArgs(args)
	root.SetOut(saida)
	root.SetErr(erro)
	if err := root.Execute(); err != nil {
		fmt.Fprintf(erro, "rastro: %v\n%s\n", err, msgs.DicaAjuda)
		return 1
	}
	return 0
}
