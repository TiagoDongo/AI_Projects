extends Node
## Teste do R01: corre os dois geradores com várias seeds, confirma que os
## labirintos são válidos (R03) e compara as métricas.

const SIZE := Vector2i(15, 15)
const SEEDS := 3


func _ready() -> void:
	run()


func run() -> void:
	print("R01: %dx%d, %d seeds por gerador" % [SIZE.x, SIZE.y, SEEDS])
	_test("Recursive Backtracking", func(s: int) -> MazeData:
		return RecursiveBacktracker.generate_maze(SIZE.x, SIZE.y, s))
	_test("Genetico", func(s: int) -> MazeData:
		return GeneticGenerator.generate_maze(SIZE.x, SIZE.y, s))


func _test(label: String, generator: Callable) -> void:
	var valid := 0
	var fitness := 0.0
	var path_len := 0.0
	var dead := 0.0
	var junc := 0.0
	var t0 := Time.get_ticks_msec()

	for s in SEEDS:
		var maze: MazeData = generator.call(s)
		# R03: tem de existir caminho da entrada à saída
		if BFSSolver.solve(maze)["found"]:
			valid += 1
		var m := MazeMetrics.compute(maze)
		fitness += MazeFitness.evaluate(maze)
		path_len += m["path_length"]
		dead += m["dead_ends"]
		junc += m["junctions"]

	var ms := Time.get_ticks_msec() - t0
	print("--- ", label)
	print("  com caminho entrada->saida: %d/%d" % [valid, SEEDS])
	print("  fitness media: %.3f" % (fitness / SEEDS))
	print("  caminho medio: %.1f | becos: %.1f | cruzamentos: %.1f" % [path_len / SEEDS, dead / SEEDS, junc / SEEDS])
	print("  tempo medio por labirinto: %.1f ms" % (float(ms) / SEEDS))
