## MazeRenderer: desenha um MazeData no painel onde esta anexado.
## Apenas desenha nao gera nem resolve labirintos
## [OBS]: Isso fica nas outras classes.
class_name MazeRenderer
extends PanelContainer

@export_group("Labirinto")
@export_range(2, 80, 1) var maze_width: int = 15
@export_range(2, 80, 1) var maze_height: int = 15
@export var seed_value: int = 0
@export_group("Aparencia do Labirinto")

## Margem, em pixeis, entre a borda do painel e o labirinto.
@export var padding: float = 16.0

## Espessura das paredes, em pixeis (limitada por 1/4 de uma celula).
@export var wall_thickness: float = 3.0

@export var floor_color := Color(0.0, 0.011, 0.146, 1.0)
@export var wall_color := Color(1.0, 1.0, 1.0, 1.0)
@export var start_color := Color(0.0, 0.878, 0.397, 1.0)
@export var exit_color := Color(0.729, 0.18, 0.216, 1.0)
## Cor do caminho da solucao (BFS / A*).
@export var path_color := Color("ff2bd6")

## Labirinto sera desenhado.
var maze: MazeData
## Caminho da solucao a desenhar por cima do labirinto (vazio = nenhum).
var path: Array[Vector2i] = []
var _warned := false

func _ready() -> void:
	# Se nao for definido um labirinto, gera um com o Recursive Backtracker.
	if maze == null:
		set_maze(RecursiveBacktracker.generate_maze(maze_width, maze_height, seed_value))

## Define o labirinto a desenhar e redesenha o painel.
## Usado para ligar a interface futuramente(botoes,outros geradores,etc)
func set_maze(new_maze: MazeData) -> void:
	maze = new_maze
	path = []  # um labirinto novo nao tem solucao desenhada
	queue_redraw()

## Define o caminho da solucao a desenhar e redesenha o painel.
func set_path(new_path: Array[Vector2i]) -> void:
	path = new_path
	queue_redraw()

func _draw() -> void:
	if maze == null or maze.width <= 0 or maze.height <= 0:
		return

	# Area util do painel e tamanho (inteiro) de cada celula,para o labirinto caber.
	var area := Rect2(Vector2.ZERO, size).grow(-padding)
	var cell := floorf(minf(area.size.x / maze.width, area.size.y / maze.height))
	if cell < 1.0:
		if size.x > 0.0 and size.y > 0.0 and not _warned:
			_warned = true
			push_warning("MazeRenderer: sem espaço para desenhar (tamanho do painel: %s, Stretch Ratio: %s). Um Stretch Ratio de 0 pode impedir o painel de ocupar o espaço livre do HBoxContainer." % [size, size_flags_stretch_ratio])
		return

	# Canto superior esquerdo do labirinto,centrado na area util.
	var board := Vector2(maze.width, maze.height) * cell
	var origin := (area.position + (area.size - board) / 2.0).floor()

	# Fundo,entrada e saida.
	var radius := cell * 0.40
	draw_rect(Rect2(origin, board), floor_color)

	# Caminho da solucao: linha pelo centro das celulas (por baixo da entrada e da saida).
	if path.size() > 1:
		var points := PackedVector2Array()
		for path_cell in path:
			points.append(origin + (Vector2(path_cell) + Vector2(0.5, 0.5)) * cell)
		draw_polyline(points, path_color, maxf(2.0, cell * 0.12), true)

	draw_circle(origin + (Vector2(maze.start) + Vector2(0.5, 0.5)) * cell, radius, start_color)
	draw_circle(origin + (Vector2(maze.exit) + Vector2(0.5, 0.5)) * cell, radius, exit_color)

	# Paredes. Cada parede foi definido como um retângulo prolongado meia espessura nas pontas,
	# para os cantos ficarem preenchidos.

	# Cada celula desenha o seu norte e o seu oeste:
	# o sul e o este so são desenhados na última linha e na última coluna,
	# porque nas restantes são o norte e o oeste da célula vizinha.

	# Espessura e meia espessura sao inteiras,
	# para as paredes ficarem todas iguais.
	var t := roundf(maxf(1.0, minf(wall_thickness, cell * 0.25)))
	var half := floorf(t / 2.0)
	for y in maze.height:
		for x in maze.width:
			var p := Vector2i(x, y)
			var corner := origin + Vector2(x, y) * cell
			if not maze.is_open(p, MazeData.NORTH):
				draw_rect(Rect2(corner.x - half, corner.y - half, cell + t, t), wall_color)
			if not maze.is_open(p, MazeData.WEST):
				draw_rect(Rect2(corner.x - half, corner.y - half, t, cell + t), wall_color)
			if y == maze.height - 1 and not maze.is_open(p, MazeData.SOUTH):
				draw_rect(Rect2(corner.x - half, corner.y + cell - half, cell + t, t), wall_color)
			if x == maze.width - 1 and not maze.is_open(p, MazeData.EAST):
				draw_rect(Rect2(corner.x + cell - half, corner.y - half, t, cell + t), wall_color)
