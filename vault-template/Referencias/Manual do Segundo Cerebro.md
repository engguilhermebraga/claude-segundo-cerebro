---
tags: [referencia, manual]
---

# Manual do Segundo Cérebro

> [!summary] O dia inteiro em 3 comandos
> `bom-dia` ao ligar · `anota "..."` durante o dia · `boa-noite` antes de desligar.
> O resto (salvar, commit, GitHub) é automático.

---

## 1. Ao ligar o computador (2 minutos)

1. Abra o terminal e digite **`bom-dia`**. Ele:
   - puxa o cérebro do GitHub (o que você mudou em outro lugar);
   - cria a nota de hoje em `Daily/`, se ainda não existir;
   - abre o Obsidian;
   - abre o Claude, que lê seus [[Objetivos]], a última nota diária e as tarefas abertas, e **propõe no máximo 3 prioridades** para hoje, cada uma ligada a um objetivo ou projeto.
2. Converse para ajustar o plano ("troca a 2 por X", "hoje só tenho a tarde"). Ele escreve o plano final na nota de hoje.
3. Saia com `/exit`. Na segunda-feira, ele também monta a nota da semana.

## 2. Durante o dia

| Situação | O que fazer |
|---|---|
| Vou trabalhar num projeto | `cproj ~/projetos/nome` (ou `novo-projeto nome`) |
| Voltar à conversa do projeto | `ccont` dentro da pasta do projeto |
| Surgiu uma ideia ou tarefa no meio de outra coisa | `anota "ligar para fulano"`: vai para a "Caixa de entrada" de hoje, sem tirar o foco |
| Terminei uma prioridade | Marque `- [x]` na nota do dia (no Obsidian ou pedindo ao Claude) |
| Quero saber onde parei num projeto | `cproj` no projeto: ele resume o contexto e os pendentes |

> [!tip] Não se perder
> Se não está nas 3 prioridades, vai para a Caixa de entrada e espera o `boa-noite`. Uma coisa de cada vez.

## 3. Antes de desligar (3 minutos)

1. Digite **`boa-noite`**. O Claude:
   - marca o que foi feito e escreve um resumo curto no "Registro";
   - esvazia a Caixa de entrada (cada item vira tarefa, ideia, nota de projeto ou é descartado);
   - lista em "Amanhã" o que ficou pendente. O `bom-dia` de amanhã começa daí.
2. `/exit` e confira a mensagem **✓ cérebro enviado ao GitHub**.
3. Pode desligar. Se esquecer, o plugin Obsidian Git também sincroniza a cada 10 minutos.

## 4. Ritmos maiores

| Quando | O que fazer | Onde fica |
|---|---|---|
| Toda segunda | O `bom-dia` cria a nota da semana: foco da semana, ligado aos objetivos | `Semanas/AAAA-Www.md` |
| Sexta ou domingo | `cerebro` → "faz minha revisão da semana" | mesma nota da semana |
| Fim do mês | `cerebro` → "faz o resumo do mês e revisa meus objetivos" | `Meses/AAAA-MM.md` |
| A cada 3 meses | Rever e reescrever o [[Objetivos]] | `Objetivos.md` |

## 5. Se pulei dias ou esqueci

Nada quebra. O `bom-dia` procura a **última** nota diária que existir, não necessariamente a de ontem, e retoma as tarefas abertas a partir dela.

---

## 6. Organização sugerida

```
segundo-cerebro/
├── Objetivos.md        ← norte: objetivos do ano e foco do trimestre
├── INDEX.md            ← lido em toda sessão do Claude
├── CLAUDE.md           ← regras do Claude
├── Daily/              ← um arquivo por dia (plano + registro + caixa de entrada)
├── Semanas/  Meses/    ← revisões
├── Projetos/           ← um arquivo por projeto (mesmo nome da pasta em ~/projetos)
├── Ideias/             ← o que ainda não virou projeto
├── Referencias/        ← Git, Claude Code, este manual, cursos, comandos
├── Trabalho/           ← contexto fixo do trabalho
└── Templates/
```

**Áreas sem criar mais pastas:** marque cada projeto com `area:` no frontmatter (`pessoal`, `trabalho`, `estudos`, `saude`, `financas`). Assim dá para perguntar ao Claude "quais projetos de estudos estão parados?" sem multiplicar pastas.

**Hierarquia que evita se perder:**

```
Objetivos (ano/trimestre)
   └── Projetos (cada um serve a um objetivo)
         └── Prioridades do dia (no máx. 3, cada uma ligada a um projeto)
```

Se uma tarefa não se liga a nenhum projeto ou objetivo, pergunte se ela precisa mesmo ser feita hoje.

## 7. Regras simples

1. **No máximo 3 prioridades por dia.** O resto é "Outras tarefas" ou fica na Caixa de entrada.
2. **Toda prioridade tem um link** `[[projeto]]` ou `[[Objetivos]]`.
3. **Capturar ≠ fazer:** `anota` agora, decide no `boa-noite`.
4. **Uma nota por projeto, uma por dia.** Nada de notas soltas sem link.
5. **Projeto parado há mais de 2 semanas:** decidir na revisão semanal se volta, pausa (`status: pausado`) ou encerra.

## 8. Cola

| Comando | Quando |
|---|---|
| `bom-dia` | Ao ligar |
| `anota "texto"` | Captura rápida |
| `cproj` / `ccont` / `novo-projeto` | Trabalhar em projetos |
| `cerebro` | Organizar notas, revisões |
| `boa-noite` | Antes de desligar |
| `cerebro-push` | Forçar envio ao GitHub |
| `atalhos` | Ver todos os atalhos |

## Ligado a
- [[Objetivos]]
- [[Comandos do Claude Code]]
