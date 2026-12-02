extends Control
## Liga a interface (Main.tscn) aos geradores, aos resolvedores e ao MazeRenderer.

const GENERATOR_GENETIC := 1   # posicao do "Genetic" no seletor de geradores
const SOLVER_ASTAR := 1        # posicao do "A*" no seletor de resolvedores
const GENETIC_MAX_SIZE := 30   # o genetico e lento em labirintos grandes

@onready var generators: OptionButton = %Generators
@onready var width_input: SpinBox = %Width
@onready var height_input: SpinBox = %Height
@onready var seed_input: SpinBox = %Seeds
@onready var generate_button: Button = %GenerateButton
@onready var solvers: OptionButton = %Solvers
@onready var solve_button: Button = %SolveButton
@onready var results_label: Label = %ResultsLabel
@onready var maze_view: MazeRenderer = %MazeView

var _maze: MazeData
var _generation_text := ""
var _solve_text := ""


func _ready() -> void:
	generate_button.pressed.connect(_on_generate_pressed)
	solve_button.pressed.connect(_on_solve_pressed)
	_on_generate_pressed()


func _on_generate_pressed() -> void:
	var width := int(width_input.value)
	var height := int(height_input.value)
	var seed_value := int(seed_input.value)
	var generator_name := generators.get_item_text(generators.selected)
	var note := ""

	# O genetico em labirintos grandes pode demorar minutos, por isso limita-se.
	if generators.selected == GENERATOR_GENETIC and (width > GENETIC_MAX_SIZE or height > GENETIC_MAX_SIZE):
		width = mini(width, GENETIC_MAX_SIZE)
		height = mini(height, GENETIC_MAX_SIZE)
		width_input.value = width
		height_input.value = height
		note = "\n(Genético limitado a %dx%d)" % [GENETIC_MAX_SIZE, GENETIC_MAX_SIZE]

	_set_busy(true)
	results_label.text = "A gerar..."
	# Espera 2 frames para o texto aparecer antes de a janela ficar ocupada.
	await get_tree().process_frame
	await get_tree().process_frame

	var start_usec := Time.get_ticks_usec()
	var new_maze: MazeData
	if generators.selected == GENERATOR_GENETIC:
		new_maze = GeneticGenerator.generate_maze(width, height, seed_value)
	else:
		new_maze = RecursiveBacktracker.generate_maze(width, height, seed_value)
	var generation_ms := (Time.get_ticks_usec() - start_usec) / 1000.0

	_maze = new_maze
	maze_view.set_maze(_maze)

	var metrics := MazeMetrics.compute(_maze)
	_generation_text = "%s\n%dx%d | seed %d | %.1f ms\nCaminho: %d | Becos: %d\nCruzamentos: %d | Fitness: %.3f%s" % [
		generator_name, width, height, seed_value, generation_ms,
		metrics["path_length"], metrics["dead_ends"],
		metrics["junctions"], MazeFitness.evaluate(_maze), note
	]
	_solve_text = ""
	_refresh_results()
	_set_busy(false)


func _on_solve_pressed() -> void:
	if _maze == null:
		return
	var solver_name := solvers.get_item_text(solvers.selected)

	var start_usec := Time.get_ticks_usec()
	var result: Dictionary
	if solvers.selected == SOLVER_ASTAR:
		result = AStarSolver.solve(_maze)
	else:
		result = BFSSolver.solve(_maze)
	var solve_ms := (Time.get_ticks_usec() - start_usec) / 1000.0

	if result["found"]:
		maze_view.set_path(result["path"])
		_solve_text = "%s: %d nós explorados\nCaminho: %d passos | %.2f ms" % [
			solver_name, result["explored"], result["path"].size() - 1, solve_ms
		]
	else:
		_solve_text = "%s: sem caminho entre entrada e saída" % solver_name
	_refresh_results()


func _refresh_results() -> void:
	results_label.text = _generation_text
	if _solve_text != "":
		results_label.text += "\n\n" + _solve_text


func _set_busy(busy: bool) -> void:
	generate_button.disabled = busy
	solve_button.disabled = busy
