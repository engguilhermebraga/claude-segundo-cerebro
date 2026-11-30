// Ponto de entrada do binário rastro. Toda a lógica fica em internal/; aqui só se liga a
// CLI ao terminal e se devolve o código de saída ao sistema.
package main

import (
	"os"

	"github.com/engguilhermebraga/rastro/internal/cli"
)

func main() {
	os.Exit(cli.Executar(os.Args[1:], os.Stdout, os.Stderr))
}
