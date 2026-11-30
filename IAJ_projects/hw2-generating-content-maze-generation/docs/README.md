# MazeLab: documentação

Gerador e avaliador de labirintos em Godot 4.7 (GDScript), feito para o trabalho
"Generating Content: Maze Generation". Implementa dois geradores (um construtivo e um
baseado em pesquisa), dois resolvedores e as métricas que ligam tudo.

## Índice

| Documento | Conteúdo |
|---|---|
| [core.md](core.md) | `MazeData`: como o labirinto é representado |
| [generators.md](generators.md) | `RecursiveBacktracker` e `GeneticGenerator` |
| [fitness.md](fitness.md) | `MazeMetrics` e `MazeFitness`: medir e avaliar um labirinto |
| [solvers.md](solvers.md) | `BFSSolver` e `AStarSolver` |

## Estrutura de pastas

```
scripts/
  core/         MazeData.gd
  generators/   RecursiveBacktracker.gd, GeneticGenerator.gd
  metrics/      MazeMetrics.gd
  fitness/      MazeFitness.gd
  solvers/      BFSSolver.gd, AStarSolver.gd
```

## Como as peças se ligam

```
MazeData  <----------- (todas as classes usam-no)

RecursiveBacktracker --gera--> MazeData
GeneticGenerator --usa RecursiveBacktracker na população inicial
GeneticGenerator --avalia com--> MazeFitness --usa--> MazeMetrics --usa--> BFSSolver
AStarSolver --resolve--> MazeData
```

Os geradores só criam labirintos, os resolvedores só os resolvem, e as métricas e a
fitness só os medem. Nenhuma destas classes sabe desenhar: a parte visual fica à parte.

## Convenções

- **Posições:** `Vector2i(x, y)`. A origem é o canto superior esquerdo e o Y cresce para baixo.
- **Seeds:** todos os geradores recebem uma seed inteira. A mesma seed dá sempre o mesmo labirinto.
- **Entrada e saída:** a entrada é `(0, 0)` e a saída é `(largura - 1, altura - 1)`.
- **Resultados dos resolvedores:** dicionário com `"path"`, `"found"` e `"explored"`.
- **Todas as funções dos geradores, resolvedores, métricas e fitness são `static`:** chamam-se
  diretamente na classe, sem criar um objeto.

## Estado dos requisitos

| ID | Requisito | Estado |
|---|---|---|
| R01 | Um gerador construtivo e um baseado em pesquisa | Feito |
| R02 | Labirintos de dimensões diferentes | Feito |
| R03 | Caminho garantido entre entrada e saída | Feito (por construção) |
| R04 | Resolução com BFS e A* | Feito |
| R05 | Métricas de complexidade | Feito (falta aplicá-las à dificuldade) |
| R06 | Experiências comparativas (30 seeds) | Por fazer |
| R07 | Função de fitness | Feito |
| R08 | Interface gráfica | Por fazer |

## Testes

- `TestMaze.gd` (cena `TestMaze`, F6): testes rápidos de cada peça no `Output`.
- `TestR01.gd`: corre os dois geradores com várias seeds, confirma que há caminho da
  entrada à saída e compara as métricas.
