class_name MazeFitness
extends RefCounted
## Função de fitness: dá uma nota ao labirinto. Quanto maior, melhor.
## Soma de métricas normalizadas (entre 0 e 1 aproximadamente), cada uma com um peso.

const DEFAULT_WEIGHTS := {
	"w_path": 1.0,       # caminho longo da entrada à saída
	"w_dead_ends": 1.0,  # muitos becos sem saída
	"w_junctions": 0.5,  # muitos cruzamentos
}

static func evaluate(maze: MazeData, weights: Dictionary = DEFAULT_WEIGHTS) -> float:
	var m := MazeMetrics.compute(maze)
	if m["path_length"] == 0:
		return 0.0  # sem caminho entre entrada e saída: pior nota possível

	var cells_total := float(maze.width * maze.height)
	var path_norm: float = m["path_length"] / cells_total
	var dead_norm: float = m["dead_end_ratio"]
	var junc_norm: float = m["junctions"] / cells_total

	return weights["w_path"] * path_norm \
		+ weights["w_dead_ends"] * dead_norm \
		+ weights["w_junctions"] * junc_norm
