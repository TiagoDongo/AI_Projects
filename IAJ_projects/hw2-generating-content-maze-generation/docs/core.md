# Core: `MazeData`

Ficheiro: `scripts/core/MazeData.gd`

Representa o labirinto como uma grelha de células. Cada célula guarda quais as passagens
que tem abertas. Não sabe gerar nem resolver labirintos: só guarda a estrutura e responde
a perguntas sobre ela.

## Representação

O labirinto começa com todas as paredes fechadas (cada célula a `0`). Os geradores abrem
passagens com `carve`.

### Direções como bits

Cada direção ocupa um bit diferente, para uma só célula guardar as quatro ao mesmo tempo.

| Direção | Valor | Binário |
|---|---|---|
| `NORTH` | 1 | `0001` |
| `SOUTH` | 2 | `0010` |
| `EAST` | 4 | `0100` |
| `WEST` | 8 | `1000` |

Exemplo: uma célula com norte e sul abertos vale `1 + 2 = 3`. O valor `3` só se obtém somando
`1` e `2`, por isso ler `3` diz sem ambiguidade que norte e sul estão abertos e o resto
fechado. É por isso que os valores são potências de 2.

- Testar um bit: `(valor & dir) != 0`
- Ligar um bit: `valor |= dir`
- Desligar um bit: `valor &= ~dir`

### Grelha 2D num array 1D

O array `cells` guarda a grelha linha a linha. A posição `(x, y)` fica no índice
`y * width + x`. Numa grelha de largura 3:

```
(0,0) (1,0) (2,0)   -> índices 0, 1, 2
(0,1) (1,1) (2,1)   -> índices 3, 4, 5
```

### Passagens simétricas

Uma passagem liga duas células, por isso é guardada nas duas: se a célula A tem o este
aberto, a célula à direita tem o oeste aberto. O `carve` e o `uncarve` tratam dos dois
lados, e é por isso que nunca deves alterar `cells` diretamente.

## Constantes

| Nome | Tipo | Descrição |
|---|---|---|
| `NORTH`, `SOUTH`, `EAST`, `WEST` | `int` | Bits das quatro direções |
| `ALL_DIRS` | `Array[int]` | As quatro direções, para as percorrer todas |
| `DELTA` | `Dictionary` | Direção para o passo `Vector2i` (norte é `(0, -1)`, porque o Y cresce para baixo) |
| `OPPOSITE` | `Dictionary` | Direção para a direção contrária |

## Variáveis

| Nome | Tipo | Descrição |
|---|---|---|
| `width`, `height` | `int` | Dimensões da grelha |
| `cells` | `PackedInt32Array` | Valor de cada célula (os bits das passagens abertas) |
| `start` | `Vector2i` | Entrada: `(0, 0)` |
| `exit` | `Vector2i` | Saída: `(width - 1, height - 1)` |

## Funções

| Função | Devolve | Descrição |
|---|---|---|
| `MazeData.new(w, h)` | `MazeData` | Cria um labirinto `w` por `h`, todo fechado |
| `index(p)` | `int` | Converte a posição `(x, y)` no índice do array `cells` |
| `in_bounds(p)` | `bool` | `true` se a posição está dentro da grelha |
| `is_open(p, dir)` | `bool` | `true` se a célula `p` tem a passagem aberta na direção `dir` |
| `carve(p, dir)` | nada | Abre a passagem de `p` na direção `dir`, nos dois lados |
| `uncarve(p, dir)` | nada | Fecha a passagem, nos dois lados (contrário do `carve`) |
| `open_neighbors(p)` | `Array[Vector2i]` | Vizinhos a que se pode ir a partir de `p` |
| `copy()` | `MazeData` | Cópia independente (o array `cells` é duplicado) |

### Notas importantes

- **`carve` e `uncarve` não verificam limites.** Quem os chama tem de garantir que o vizinho
  existe (com `in_bounds`).
- **`open_neighbors` não precisa de `in_bounds`:** se há passagem aberta, o vizinho existe.
- **`copy()` é essencial no algoritmo genético.** Sem a cópia, dois labirintos partilhariam o
  mesmo array e mutar um mudava o outro.

## Exemplo

```gdscript
var maze := MazeData.new(5, 5)
print(maze.is_open(Vector2i(0, 0), MazeData.EAST))   # false (tudo fechado)
maze.carve(Vector2i(0, 0), MazeData.EAST)
print(maze.is_open(Vector2i(0, 0), MazeData.EAST))   # true
print(maze.is_open(Vector2i(1, 0), MazeData.WEST))   # true (o outro lado também abriu)
print(maze.open_neighbors(Vector2i(0, 0)))           # [(1, 0)]
```
