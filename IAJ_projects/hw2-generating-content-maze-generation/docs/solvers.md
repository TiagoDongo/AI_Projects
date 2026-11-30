# Resolvedores

Encontram o caminho entre a entrada (`maze.start`) e a saída (`maze.exit`) de um labirinto.
Há dois, e os dois devolvem o mesmo formato, por isso podem ser trocados e comparados.

## Resultado (igual nos dois)

| Chave | Tipo | Descrição |
|---|---|---|
| `"path"` | `Array[Vector2i]` | Células do caminho, da entrada à saída (inclui as duas). Vazio se não há caminho |
| `"found"` | `bool` | `true` se a saída foi alcançada |
| `"explored"` | `int` | Quantas células o algoritmo explorou (os "nós explorados" do enunciado) |

O número de **passos** do caminho é `path.size() - 1`, porque o caminho lista células.

---

## `BFSSolver` (pesquisa em largura)

Ficheiro: `scripts/solvers/BFSSolver.gd`

### Como funciona

Explora o labirinto **por camadas**: primeiro as células a 1 passo da entrada, depois as a 2
passos, e assim por diante, como uma onda a alastrar. Na primeira vez que a onda chega à saída,
o caminho feito é o mais curto (com custo uniforme por passo).

Usa:

- Uma **fila** das células por explorar (tira da frente com `pop_front()`).
- Um dicionário `came_from`, que guarda, para cada célula, de onde se veio. Serve também de
  "visitadas": se uma célula é chave, já foi vista.

No fim, reconstrói o caminho andando para trás da saída até à entrada com o `came_from`, e
inverte a lista.

### Função

| Função | Devolve | Descrição |
|---|---|---|
| `BFSSolver.solve(maze)` | `Dictionary` | Resolve o labirinto |

### Propriedades

- Encontra sempre o caminho mais curto.
- Custo proporcional ao número de células e de passagens.
- Não usa nenhuma estimativa da posição da saída, por isso explora em todas as direções.

### Diferença para o `RecursiveBacktracker`

Os dois percorrem o labirinto, mas com estruturas diferentes: o gerador usa uma **pilha**
(sai o último a entrar, mergulha fundo), e o BFS usa uma **fila** (sai o primeiro a entrar,
alastra por camadas).

### Exemplo

```gdscript
var maze := RecursiveBacktracker.generate_maze(10, 10, 1)
var result := BFSSolver.solve(maze)
print(result["found"])          # true
print(result["path"].size())    # 63
print(result["explored"])       # 78
```

---

## `AStarSolver` (A*)

Ficheiro: `scripts/solvers/AStarSolver.gd`

### Como funciona

É como o BFS, mas explora primeiro as células que **parecem estar mais perto da saída**. Para
cada célula calcula:

- **g** (`g_score`): passos já dados desde a entrada até lá.
- **h** (`heuristic`): estimativa dos passos que faltam até à saída. Usa a **distância de
  Manhattan** (`|dx| + |dy|`), que ignora as paredes.
- **f = g + h**: a nota da célula. Em cada volta explora a que tem o **menor f**.

Guarda as células por explorar numa lista (`unexplored_cells`) e as já exploradas num
dicionário (`explored_cells`). Se encontra um caminho mais curto até uma célula já conhecida,
atualiza-a.

### Funções

| Função | Devolve | Descrição |
|---|---|---|
| `AStarSolver.solve(maze)` | `Dictionary` | Resolve o labirinto |
| `AStarSolver.heuristic(a, b)` | `int` | Distância de Manhattan entre duas posições |

### Propriedades

- **Encontra o caminho mais curto**, porque a heurística nunca sobrestima: cada passo custa 1
  e as paredes só podem aumentar a distância real, nunca diminuí-la.
- A escolha da célula com menor f faz-se percorrendo a lista inteira em cada volta. É simples
  e chega para labirintos deste tamanho; uma fila de prioridade (heap) seria mais rápida em
  labirintos muito grandes.

### Exemplo

```gdscript
var maze := RecursiveBacktracker.generate_maze(10, 10, 1)
var result := AStarSolver.solve(maze)
print(result["path"].size())    # 63
print(result["explored"])       # 76
```

---

## Comparação BFS e A*

Labirintos do Recursive Backtracking:

| Labirinto | BFS: caminho / explorou | A*: caminho / explorou |
|---|---|---|
| 10×10, seed 1 | 63 / 78 | 63 / 76 |
| 10×10, seed 2 | 71 / 92 | 71 / 87 |
| 20×20, seed 1 | 131 / 166 | 131 / 162 |
| 30×30, seed 1 | 507 / 883 | 507 / 852 |

Nos quatro casos os dois encontram o **mesmo caminho**, e o A* explora só **um pouco menos**
células.

### Porquê tão pouca diferença

Num labirinto perfeito só há um caminho possível entre a entrada e a saída. As paredes fazem
com que a estimativa em linha reta se engane muitas vezes: a célula que parece mais perto da
saída é frequentemente um beco sem saída, e o A* tem de a explorar na mesma. O A* ganha
muito em mapas abertos, com poucos obstáculos, e aqui a vantagem é pequena.

### Casos limite

- Um labirinto sem nenhuma passagem aberta (ou sem ligação entre entrada e saída) dá
  `found: false` e `path` vazio, nos dois resolvedores.
- Nos labirintos gerados por este projeto isso nunca acontece, porque são todos perfeitos.
