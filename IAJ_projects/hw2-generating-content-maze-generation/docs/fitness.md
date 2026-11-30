# Métricas e fitness

Duas classes que dão números a um labirinto:

- `MazeMetrics` **mede** o labirinto (comprimento do caminho, becos, cruzamentos).
- `MazeFitness` **dá uma nota** ao labirinto, combinando essas medidas.

O algoritmo genético usa a nota para decidir que labirintos sobrevivem. Os resultados das
métricas também servem para as experiências e para a dificuldade.

---

## `MazeMetrics`

Ficheiro: `scripts/metrics/MazeMetrics.gd`

### Função

| Função | Devolve | Descrição |
|---|---|---|
| `MazeMetrics.compute(maze)` | `Dictionary` | Calcula as métricas de um labirinto |

### Resultado

| Chave | Tipo | Descrição |
|---|---|---|
| `"path_length"` | `int` | Passos do caminho da entrada à saída (células do caminho menos 1). É `0` se não há caminho |
| `"dead_ends"` | `int` | Becos sem saída: células com **uma só** passagem aberta |
| `"junctions"` | `int` | Cruzamentos: células com **três ou mais** passagens abertas |
| `"dead_end_ratio"` | `float` | `dead_ends` a dividir pelo total de células |

### Notas

- O número de passagens de uma célula é o tamanho da lista que `open_neighbors` devolve.
- **A entrada e a saída não contam como becos sem saída.** Ficam quase sempre com uma só
  passagem por estarem nos cantos; contá-las inflacionaria o número em 2 em todos os labirintos.
- O caminho vem do `BFSSolver`, por isso a medida é o caminho mais curto.
- `dead_end_ratio` converte para `float` antes de dividir, porque em GDScript dividir dois
  inteiros dá um inteiro (`12 / 100` seria `0`).

### Valores de referência

Labirintos 10×10 do Recursive Backtracking:

| Seed | `path_length` | `dead_ends` | `junctions` | `dead_end_ratio` |
|---|---|---|---|---|
| 1 | 62 | 12 | 11 | 0.12 |
| 2 | 70 | 11 | 11 | 0.11 |

Um labirinto sem nenhuma passagem aberta dá tudo a `0`.

### Exemplo

```gdscript
var maze := RecursiveBacktracker.generate_maze(10, 10, 1)
print(MazeMetrics.compute(maze))
# { "path_length": 62, "dead_ends": 12, "junctions": 11, "dead_end_ratio": 0.12 }
```

---

## `MazeFitness`

Ficheiro: `scripts/fitness/MazeFitness.gd`

### Como funciona

A fitness é uma soma ponderada de três medidas, cada uma normalizada pelo número de células
para ficar entre 0 e 1 aproximadamente e ser comparável entre tamanhos:

```
fitness = w_path       * (path_length / células)
		+ w_dead_ends  * dead_end_ratio
		+ w_junctions  * (junctions / células)
```

**Quanto maior, melhor.** Se não existe caminho entre a entrada e a saída, devolve `0`
(a pior nota).

### Função

| Função | Devolve | Descrição |
|---|---|---|
| `MazeFitness.evaluate(maze, weights := DEFAULT_WEIGHTS)` | `float` | Nota do labirinto |

### Pesos

| Peso | Por defeito | O que premeia |
|---|---|---|
| `w_path` | 1.0 | Caminho longo da entrada à saída |
| `w_dead_ends` | 1.0 | Muitos becos sem saída |
| `w_junctions` | 0.5 | Muitos cruzamentos |

Com os pesos por defeito, o objetivo é um labirinto "difícil": caminho longo, muitos becos e
muitas bifurcações.

### Experimentar outras funções de fitness

O enunciado pede para experimentar várias funções de fitness e discutir as diferenças. Basta
mudar os pesos, sem alterar o código:

```gdscript
# só o comprimento do caminho
var weights := { "w_path": 1.0, "w_dead_ends": 0.0, "w_junctions": 0.0 }
var maze := GeneticGenerator.generate_maze(20, 20, 1, { "weights": weights })
print(MazeFitness.evaluate(maze, weights))
```

Um peso negativo penaliza em vez de premiar essa medida.

### Valores de referência

Fitness média sobre 30 labirintos Recursive Backtracking 20×20, pesos por defeito: **0.508**.
O melhor labirinto do genético (20×20, seed 1) chegou a **0.883**.

### Limitações

- A fitness é só uma definição de "bom". Um labirinto com nota alta não é, necessariamente,
  mais divertido: só tem mais caminho, becos e cruzamentos.
- Depende de métricas que, num labirinto perfeito, estão relacionadas entre si (mais becos
  implica mais cruzamentos), por isso os pesos não são totalmente independentes.
