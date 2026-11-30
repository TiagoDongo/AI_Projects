class_name GeneticGenerator
extends RefCounted
## Gerador baseado em pesquisa: algoritmo genético.
## Indivíduo = labirinto perfeito (árvore: todas as células ligadas, sem ciclos).
## Cruzamento e mutação preservam isso, por isso há sempre caminho entre entrada e saída.

const DEFAULTS := {
	"population_size": 30,
	"generations": 40,
	"elites": 2,
	"tournament_size": 3,
	"mutation_rate": 0.8,
	"mutation_swaps": 3,
	"weights": MazeFitness.DEFAULT_WEIGHTS,
}


## Devolve só o melhor labirinto (mesma forma do RecursiveBacktracker.generate_maze).
static func generate_maze(width: int, height: int, seed_value: int, params: Dictionary = {}) -> MazeData:
	return evolve(width, height, seed_value, params)["best"]


## Corre a evolução e devolve o melhor labirinto e o histórico da fitness por geração.
static func evolve(width: int, height: int, seed_value: int, params: Dictionary = {}) -> Dictionary:
	var cfg := DEFAULTS.duplicate()
	cfg.merge(params, true)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	# População inicial: labirintos do Recursive Backtracking com seeds diferentes
	var population: Array[MazeData] = []
	for i in cfg["population_size"]:
		population.append(RecursiveBacktracker.generate_maze(width, height, rng.randi()))

	var best: MazeData = null
	var best_fitness := -INF
	var best_history: Array[float] = []
	var mean_history: Array[float] = []

	for g in cfg["generations"]:
		# 1) avaliar
		var fits: Array[float] = []
		for maze in population:
			fits.append(MazeFitness.evaluate(maze, cfg["weights"]))

		# 2) ordenar índices do melhor para o pior
		var order: Array[int] = []
		for i in population.size():
			order.append(i)
		order.sort_custom(func(i: int, j: int) -> bool: return fits[i] > fits[j])

		# 3) registar estatísticas
		var total := 0.0
		for f in fits:
			total += f
		best_history.append(fits[order[0]])
		mean_history.append(total / fits.size())
		if fits[order[0]] > best_fitness:
			best_fitness = fits[order[0]]
			best = population[order[0]].copy()

		if g == cfg["generations"] - 1:
			break

		# 4) nova geração: elitismo + filhos
		var next: Array[MazeData] = []
		for e in cfg["elites"]:
			next.append(population[order[e]])
		while next.size() < population.size():
			var parent_a := population[_tournament(fits, cfg["tournament_size"], rng)]
			var parent_b := population[_tournament(fits, cfg["tournament_size"], rng)]
			var child := crossover(parent_a, parent_b, rng)
			if rng.randf() < cfg["mutation_rate"]:
				for s in cfg["mutation_swaps"]:
					mutate(child, rng)
			next.append(child)
		population = next

	return {
		"best": best,
		"best_fitness": best_fitness,
		"best_history": best_history,
		"mean_history": mean_history,
	}


## Seleção por torneio: sorteia k indivíduos e devolve o índice do melhor.
static func _tournament(fits: Array[float], k: int, rng: RandomNumberGenerator) -> int:
	var winner := rng.randi_range(0, fits.size() - 1)
	for i in k - 1:
		var challenger := rng.randi_range(0, fits.size() - 1)
		if fits[challenger] > fits[winner]:
			winner = challenger
	return winner


## Cruzamento: junta as passagens dos dois pais e constrói uma árvore só com elas.
## As passagens comuns entram sempre; as restantes entram por ordem aleatória,
## se não criarem ciclos (union-find). A união de duas árvores é ligada,
## por isso o filho fica sempre com todas as células ligadas.
static func crossover(a: MazeData, b: MazeData, rng: RandomNumberGenerator) -> MazeData:
	var child := MazeData.new(a.width, a.height)

	var common: Array = []
	var others: Array = []
	for y in a.height:
		for x in a.width:
			var p := Vector2i(x, y)
			for dir in [MazeData.EAST, MazeData.SOUTH]:
				var in_a := a.is_open(p, dir)
				var in_b := b.is_open(p, dir)
				if in_a and in_b:
					common.append([p, dir])
				elif in_a or in_b:
					others.append([p, dir])
	_shuffle(others, rng)

	var parent := PackedInt32Array()
	parent.resize(a.width * a.height)
	for i in parent.size():
		parent[i] = i

	for edge in common + others:
		var p: Vector2i = edge[0]
		var dir: int = edge[1]
		var q: Vector2i = p + MazeData.DELTA[dir]
		var root_p := _find(parent, child.index(p))
		var root_q := _find(parent, child.index(q))
		if root_p != root_q:
			parent[root_p] = root_q
			child.carve(p, dir)
	return child


## Mutação: abre uma parede ao acaso (cria um ciclo) e fecha uma passagem desse ciclo.
## O labirinto continua a ser uma árvore, por isso continua a ter caminho.
static func mutate(maze: MazeData, rng: RandomNumberGenerator) -> void:
	var closed: Array = []
	for y in maze.height:
		for x in maze.width:
			var p := Vector2i(x, y)
			for dir in [MazeData.EAST, MazeData.SOUTH]:
				if maze.in_bounds(p + MazeData.DELTA[dir]) and not maze.is_open(p, dir):
					closed.append([p, dir])
	if closed.is_empty():
		return

	var pick: Array = closed[rng.randi_range(0, closed.size() - 1)]
	var a: Vector2i = pick[0]
	var dir: int = pick[1]
	var b: Vector2i = a + MazeData.DELTA[dir]

	var path := _path_between(maze, a, b)   # caminho atual entre as duas células
	maze.carve(a, dir)                       # fecha o ciclo...

	var i := rng.randi_range(0, path.size() - 2)
	var step: Vector2i = path[i + 1] - path[i]
	for d in MazeData.ALL_DIRS:
		if MazeData.DELTA[d] == step:
			maze.uncarve(path[i], d)         # ...e quebra-o noutro sítio
			break


## BFS simples entre duas células quaisquer.
static func _path_between(maze: MazeData, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var queue: Array[Vector2i] = [from]
	var came_from := {from: from}
	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		if current == to:
			break
		for neighbor in maze.open_neighbors(current):
			if not came_from.has(neighbor):
				came_from[neighbor] = current
				queue.push_back(neighbor)
	var path: Array[Vector2i] = []
	var step: Vector2i = to
	while step != from:
		path.push_back(step)
		step = came_from[step]
	path.push_back(from)
	path.reverse()
	return path


static func _find(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


## Baralha com o nosso gerador (o shuffle() do Godot ignora a seed).
static func _shuffle(arr: Array, rng: RandomNumberGenerator) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
