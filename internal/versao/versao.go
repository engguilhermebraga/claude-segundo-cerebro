// Package versao guarda a versão do binário.
package versao

// Versao é "dev" no desenvolvimento. O build de release grava a versão real sem editar o
// código: go build -ldflags "-X github.com/engguilhermebraga/rastro/internal/versao.Versao=2.0.0".
var Versao = "dev"
