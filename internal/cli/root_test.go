package cli

import (
	"bytes"
	"strings"
	"testing"

	"github.com/engguilhermebraga/rastro/internal/msgs"
)

// roda executa a CLI em memória e devolve o código de saída, a saída e os erros.
// bytes.Buffer faz o papel do terminal: guarda o que a CLI escreveria na tela.
func roda(t *testing.T, args ...string) (int, string, string) {
	t.Helper()
	var saida, erro bytes.Buffer
	codigo := Executar(args, &saida, &erro)
	return codigo, saida.String(), erro.String()
}

func TestVersao(t *testing.T) {
	for _, flag := range []string{"--version", "-v"} {
		// t.Run cria um subteste com nome próprio, que aparece separado no relatório.
		t.Run(flag, func(t *testing.T) {
			codigo, saida, erro := roda(t, flag)
			if codigo != 0 || saida != "rastro dev\n" || erro != "" {
				t.Fatalf("código %d, saída %q, erro %q; esperava 0, %q, vazio", codigo, saida, "rastro dev\n", erro)
			}
		})
	}
}

func TestAjudaEmPortugues(t *testing.T) {
	casos := map[string][]string{
		"sem argumentos": {},
		"--help":         {"--help"},
		"-h":             {"-h"},
		"help":           {"help"},
	}
	for nome, args := range casos {
		t.Run(nome, func(t *testing.T) {
			codigo, saida, erro := roda(t, args...)
			if codigo != 0 || erro != "" {
				t.Fatalf("código %d, erro %q; esperava 0 e erro vazio", codigo, erro)
			}
			for _, esperado := range []string{msgs.RootLongo, "Uso:", "rastro [opções]", "Opções:", msgs.FlagAjuda, msgs.FlagVersao} {
				if !strings.Contains(saida, esperado) {
					t.Errorf("a ajuda não contém %q:\n%s", esperado, saida)
				}
			}
			// Textos padrão do cobra, em inglês, não podem aparecer.
			for _, ingles := range []string{"Usage:", "Flags:", "help for", "version for", "completion", "Available Commands"} {
				if strings.Contains(saida, ingles) {
					t.Errorf("a ajuda ainda tem o texto em inglês %q:\n%s", ingles, saida)
				}
			}
		})
	}
}

func TestErros(t *testing.T) {
	casos := []struct {
		nome     string
		args     []string
		esperado string
	}{
		{"comando desconhecido", []string{"xyz"}, `comando desconhecido "xyz"`},
		{"opção longa desconhecida", []string{"--xyz"}, "opção desconhecida: --xyz"},
		{"opção curta desconhecida", []string{"-x"}, "opção desconhecida: -x"},
		{"ajuda de comando desconhecido", []string{"help", "xyz"}, `comando desconhecido "xyz"`},
	}
	for _, c := range casos {
		t.Run(c.nome, func(t *testing.T) {
			codigo, saida, erro := roda(t, c.args...)
			if codigo != 1 {
				t.Errorf("código %d; esperava 1", codigo)
			}
			if !strings.Contains(erro, c.esperado) || !strings.Contains(erro, msgs.DicaAjuda) {
				t.Errorf("erro %q; esperava conter %q e a dica %q", erro, c.esperado, msgs.DicaAjuda)
			}
			if saida != "" {
				t.Errorf("a saída devia ficar vazia em caso de erro, veio %q", saida)
			}
		})
	}
}
