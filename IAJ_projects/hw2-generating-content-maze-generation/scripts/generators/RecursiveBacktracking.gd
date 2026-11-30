class_name RecursiveBacktracker
extends RefCounted

static func generate_maze(width: int, height: int, seed_value: int) -> MazeData:
	var maze := MazeData.new(width, height)
	var random_generation = RandomNumberGenerator.new()
	random_generation.seed = seed_value
	var visited_cells := PackedByteArray()
	visited_cells.resize(width*height)
	var stack: Array[Vector2i] = []
	visited_cells[maze.index(maze.start)] = 1
	stack.push_back(maze.start)
	
	while not stack.is_empty():
		var current: Vector2i = stack.back()
		
		var options: Array[int] = [] 
		for dir in MazeData.ALL_DIRS:
			var candidate: Vector2i = current + MazeData.DELTA[dir]
			if maze.in_bounds(candidate) and visited_cells[maze.index(candidate)] == 0:
				options.append(dir)
				
		if options.is_empty():
			stack.pop_back()
		else:
			var chosen: int = options[random_generation.randi_range(0, options.size()-1)]
			var next_cell: Vector2i = current + MazeData.DELTA[chosen]
			maze.carve(current, chosen)
			visited_cells[maze.index(next_cell)] = 1
			stack.push_back(next_cell)
	
	return maze
