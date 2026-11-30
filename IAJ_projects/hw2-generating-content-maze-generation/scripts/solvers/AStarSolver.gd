class_name  AStarSolver
extends RefCounted

static func heuristic(a: Vector2i, b: Vector2i) -> int:
	return abs(a.x - b.x) + abs(a.y - b.y)
	
static func solve(maze: MazeData) -> Dictionary:
	var unexplored_cells: Array[Vector2i] = [maze.start]
	var came_from_cell := {maze.start: maze.start}
	var g_score := {maze.start: 0}
	var explored_cells := {}
	var explored := 0
	
	while not unexplored_cells.is_empty():
		var  current_cell: Vector2i = unexplored_cells[0]
		var lowest_total_cost: int = g_score[current_cell] + heuristic(current_cell, maze.exit)
		for next_cell in unexplored_cells:
			var next_cell_total_cost: int = g_score[next_cell] + heuristic(next_cell, maze.exit)
			if next_cell_total_cost < lowest_total_cost:
				lowest_total_cost = next_cell_total_cost
				current_cell = next_cell
		unexplored_cells.erase(current_cell)
		explored += 1
		
		if current_cell == maze.exit:
			break
		
		explored_cells[current_cell] = true
		
		for neighbor_cell in maze.open_neighbors(current_cell):
			if explored_cells.has(neighbor_cell):
				continue
			
			var steps_to_neighbor: int = g_score[current_cell] + 1
			if not g_score.has(neighbor_cell) or steps_to_neighbor < g_score[neighbor_cell]:
				came_from_cell[neighbor_cell] = current_cell
				g_score[neighbor_cell] = steps_to_neighbor 
				if not unexplored_cells.has(neighbor_cell):
					unexplored_cells.push_back(neighbor_cell)
				
	var path: Array[Vector2i] = []
	var found: bool = came_from_cell.has(maze.exit)
	
	if found:
		var step: Vector2i = maze.exit
		while step != maze.start:
			path.push_back(step)
			step = came_from_cell[step]
		path.push_back(maze.start)
		path.reverse()
	return { "path": path, "found": found, "explored": explored }
