# Geradores

Os geradores criam um `MazeData` com passagens abertas. Há dois: um construtivo
(`RecursiveBacktracker`) e um baseado em pesquisa (`GeneticGenerator`).

Os dois produzem **labirintos perfeitos**: todas as células estão ligadas entre si e não há
ciclos (matematicamente, uma árvore). Um labirinto perfeito de `w * h` células tem sempre
exatamente `w * h - 1` passagens, e há exatamente um caminho entre quaisquer duas células.
Isto garante o requisito R03 (existe sempre caminho da entrada à saída).

---

## `RecursiveBacktracker` (construtivo)

Ficheiro: `scripts/generators/RecursiveBacktracker.gd`

### Como funciona

É uma pesquisa em profundidade (DFS) aleatória:

1. Começa na entrada e marca-a como visitada.
2. Olha para os vizinhos que ainda não foram visitados.
3. Se há algum, escolhe um ao acaso, abre a passagem para ele, marca-o como visitado e passa
   a estar nele.
4. Se não há nenhum (ficou preso), recua para a célula anterior.
5. Termina quando recuou até ao início e já não há para onde ir.

Para recuar usa uma **pilha** com as células por onde passou. A pilha é explícita, e não
recursão real, para não rebentar em labirintos grandes.

### Função

| Função | Devolve | Descrição |
|---|---|---|
| `RecursiveBacktracker.generate_maze(width, height, seed_value)` | `MazeData` | Gera um labirinto perfeito |

### Propriedades

- **Corredores longos e poucas ramificações**, porque o DFS "mergulha" o mais fundo possível
  antes de recuar.
- **Reprodutível:** usa um `RandomNumberGenerator` próprio com a seed dada, por isso a mesma
  seed dá sempre o mesmo labirinto.
- **Rápido:** custo proporcional ao número de células (`O(w * h)`). Um labirinto 100×100
  demorou cerca de 35 ms na máquina de desenvolvimento.

### Exemplo

```gdscript
var maze := RecursiveBacktracker.generate_maze(20, 20, 42)
```

---

## `GeneticGenerator` (baseado em pesquisa)

Ficheiro: `scripts/generators/GeneticGenerator.gd`

### Ideia

Em vez de construir um bom labirinto de uma vez, mantém uma **população** de labirintos e
deixa os melhores "reproduzirem-se" ao longo de várias gerações, até a população melhorar
segundo a função de fitness (ver [fitness.md](fitness.md)).

| Conceito | No projeto |
|---|---|
| Indivíduo | Um labirinto perfeito (`MazeData`) |
| População | `population_size` labirintos |
| Fitness | `MazeFitness.evaluate` |
| Seleção | Torneio |
| Cruzamento | União das passagens dos pais + reconstrução de uma árvore |
| Mutação | Troca de passagem (abre uma parede e fecha outra) |
| Elitismo | Os melhores passam sempre à geração seguinte |

### Ciclo

1. **População inicial:** labirintos do Recursive Backtracking, cada um com uma seed diferente.
2. **Avaliar** a fitness de cada indivíduo.
3. **Registar** a melhor fitness e a média da geração (para o gráfico de evolução).
4. **Nova geração:** os `elites` melhores passam tal como estão; os restantes são filhos de
   dois pais escolhidos por torneio, cruzados e (com uma probabilidade) mutados.
5. Repetir durante `generations` gerações. O resultado é o melhor labirinto visto.

### Cruzamento (`crossover`)

Cortar duas grelhas ao meio e colar as metades quase sempre parte o caminho entre a entrada e
a saída. Por isso o cruzamento trabalha com as **passagens**:

1. Junta as passagens dos dois pais. As passagens que os dois têm em comum entram sempre.
2. As restantes são baralhadas e entram uma a uma, **só se não criarem um ciclo** (verificado
   com union-find, como no algoritmo de Kruskal).

A união de duas árvores é um grafo ligado, por isso o filho fica sempre com todas as células
ligadas e sem ciclos.

### Mutação (`mutate`)

Troca de passagem, em dois passos:

1. Escolhe uma parede fechada ao acaso e abre-a. Isto cria exatamente um ciclo.
2. Encontra o caminho que já existia entre as duas células (BFS) e fecha uma passagem desse
   caminho escolhida ao acaso. O ciclo desaparece.

O resultado continua a ser uma árvore. Com o cruzamento e a mutação assim, o labirinto
**nunca perde a ligação entre a entrada e a saída**, por isso não é preciso nenhum passo de
reparação.

### Funções

| Função | Devolve | Descrição |
|---|---|---|
| `generate_maze(width, height, seed_value, params := {})` | `MazeData` | Devolve só o melhor labirinto (mesma forma do `RecursiveBacktracker`) |
| `evolve(width, height, seed_value, params := {})` | `Dictionary` | Corre a evolução e devolve o resultado completo |
| `crossover(a, b, rng)` | `MazeData` | Filho de dois pais |
| `mutate(maze, rng)` | nada | Muta o labirinto no próprio objeto |

Funções internas (começam por `_`): `_tournament`, `_path_between`, `_find`, `_shuffle`.
O `_shuffle` existe porque o `shuffle()` do Godot ignora a seed e quebraria a reprodutibilidade.

### Resultado de `evolve`

| Chave | Tipo | Descrição |
|---|---|---|
| `"best"` | `MazeData` | Melhor labirinto encontrado |
| `"best_fitness"` | `float` | A sua fitness |
| `"best_history"` | `Array[float]` | Melhor fitness de cada geração |
| `"mean_history"` | `Array[float]` | Fitness média de cada geração |

### Parâmetros (`params`)

Passa só os que queres mudar; os restantes ficam com o valor por defeito.

| Parâmetro | Por defeito | Descrição |
|---|---|---|
| `population_size` | 30 | Labirintos por geração |
| `generations` | 40 | Número de gerações |
| `elites` | 2 | Melhores que passam sempre à geração seguinte |
| `tournament_size` | 3 | Indivíduos sorteados em cada torneio |
| `mutation_rate` | 0.8 | Probabilidade de um filho ser mutado |
| `mutation_swaps` | 3 | Trocas de passagem por mutação |
| `weights` | ver [fitness.md](fitness.md) | Pesos da fitness |

### Exemplo

```gdscript
var result := GeneticGenerator.evolve(20, 20, 1)
print(result["best_history"][0], " -> ", result["best_history"][-1])
print(MazeMetrics.compute(result["best"]))

# só o labirinto, com outros parâmetros
var maze := GeneticGenerator.generate_maze(20, 20, 1, { "generations": 80 })
```

### Resultados observados

Medidos em labirintos 15×15, com 10 seeds (0 a 9), parâmetros por defeito:

| | Recursive Backtracking | Genético |
|---|---|---|
| Com caminho entrada-saída | 10/10 | 10/10 |
| Fitness média | 0.568 | 0.907 |
| Caminho médio (passos) | 91.4 | 143.2 |
| Becos sem saída | 24.6 | 41.2 |
| Cruzamentos | 23.6 | 39.2 |
| Tempo por labirinto (inclui a avaliação) | cerca de 2 ms | cerca de 2300 ms |

Num 20×20 com seed 1, a fitness do melhor sobe de 0.756 (geração 1) para 0.883 (geração 40),
e a média da população de 0.532 para 0.776.

### Limitações

- **A fitness mais alta do genético não prova que seja "melhor":** foi feito para maximizar
  exatamente essa nota. O que a tabela mostra é que o algoritmo faz o que se lhe pede.
- **Custo:** é cerca de mil vezes mais lento. A avaliação (métricas mais BFS) de cada
  indivíduo, em cada geração, domina o tempo.
- **Só produz labirintos perfeitos** (sem ciclos). Para ter ciclos e rotas alternativas seria
  preciso mudar a representação.
- A comparação de tempos depende do computador; os valores acima foram medidos numa máquina
  de desenvolvimento e no teu PC serão mais altos.
