class_name  BFSSolver
extends RefCounted

static func solve(maze: MazeData) -> Dictionary:
	var queue: Array[Vector2i] = [maze.start]
	var came_from := {maze.start: maze.start}
	var explored := 0

	while not queue.is_empty():
		var current: Vector2i = queue.pop_front()
		explored += 1

		if current == maze.exit:
			break

		for neighbor in maze.open_neighbors(current):
			if not came_from.has(neighbor):
				came_from[neighbor] = current 
				queue.push_back(neighbor)

	var path: Array[Vector2i] = []
	var found: bool = came_from.has(maze.exit)
	
	if found:
		var step: Vector2i = maze.exit
		while step != maze.start:
			path.push_back(step)
			step = came_from[step]
		path.push_back(maze.start)
		path.reverse()
	return { "path": path, "found": found, "explored": explored }
