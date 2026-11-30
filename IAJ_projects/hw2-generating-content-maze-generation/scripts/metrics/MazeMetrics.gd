class_name MazeMetrics
extends RefCounted

static func compute(maze: MazeData) -> Dictionary:
	var dead_ends := 0
	var junctions := 0

	for y in maze.height:
		for x in maze.width:
			var p := Vector2i(x, y)
			var n := maze.open_neighbors(p).size()
			if n == 1 and p != maze.start and p != maze.exit:
				dead_ends += 1
			elif n >= 3:
				junctions += 1

	var result := BFSSolver.solve(maze)
	var path_length := 0
	if result["found"]:
		path_length = result["path"].size() - 1

	return {
		"path_length": path_length,
		"dead_ends": dead_ends,
		"junctions": junctions,
		"dead_end_ratio": float(dead_ends) / (maze.width * maze.height),
	}
