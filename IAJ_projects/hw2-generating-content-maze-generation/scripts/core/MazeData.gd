## MazeData: o modelo de um labirinto.
## Um labirinto é uma grelha retangular de células. No início cada célula está
## isolada das vizinhas, e o labirinto nasce de abrir passagens entre células
## adjacentes. Esta classe guarda essa estrutura e responde a perguntas sobre ela.
## Não sabe gerar nem resolver labirintos: isso fica para outras classes.
class_name MazeData
extends RefCounted

# Constantes de direções
const NORTH:= 1 #0001
const SOUTH:= 2 #0010
const EAST:= 4 #0100
const WEST:= 8 #1000

#Array das quatro direções
const ALL_DIRS: Array[int] = [NORTH, SOUTH, EAST, WEST]

## Dicionário dos passos (x, y) de cada direção.
## O Y cresce para baixo.
const DELTA := {
	NORTH: Vector2i(0, -1),
	SOUTH: Vector2i(0, 1),
	EAST: Vector2i(1, 0),
	WEST: Vector2i(-1, 0)
}

## Dicionario das direções opostas.
const OPPOSITE := {
	NORTH: SOUTH,
	SOUTH: NORTH,
	EAST: WEST,
	WEST: EAST
}

# Largura, altura, células, entrada e saída.
var width: int
var height: int
var cells: PackedInt32Array
var start: Vector2i
var exit: Vector2i

## Cria a grelha w x h com tudo fechado.
func _init(w: int, h: int) -> void:
	width = w
	height = h
	cells = PackedInt32Array()
	cells.resize(w*h)
	start = Vector2i(0, 0)
	exit = Vector2i(w - 1, h - 1)

## Posição (x, y) para índice do array
func index(p: Vector2i) -> int:
	return p.y * width + p.x

## Verifica se a posição para dentro da grelha
func in_bounds(p: Vector2i) -> bool:
	if !(p.x >= 0) or !(p.x < width):
		return false
	
	if !(p.y >= 0) or !(p.y < height):
		return false
		
	return true

## Verifica se há passagem na direção dir
func is_open(p: Vector2i, dir: int) -> bool:
	var cell_value = cells[index(p)] & dir
	return cell_value != 0

##Abre a passagem nos dois lados. Não verifica limites
func carve(p: Vector2i, dir: int) -> void:
	var neighbor: Vector2i = p + DELTA[dir] 
	
	cells[index(p)] |= dir
	cells[index(neighbor)] |= OPPOSITE[dir]

## Devolve a lista de vizinhos que se pode ir a partir da posição que se encontra.
func open_neighbors(p: Vector2i) -> Array[Vector2i]:
	var results: Array[Vector2i] = []
	for dir in ALL_DIRS:
		if is_open(p, dir) == true:
			var neighbor: Vector2i = p + DELTA[dir]
			results.push_back(neighbor)
	return results
	
## Cria um labirinto novo, igual a este, mas independente.
func copy() -> MazeData:
	var other := MazeData.new(width, height)
	other.cells = cells.duplicate()
	other.start = start
	other.exit = exit
	return other
	

## Fecha a passagem de p na direção dir, nos dois lados. Contrário do carve.
func uncarve(p: Vector2i, dir: int) -> void:
	var neighbor: Vector2i = p + DELTA[dir]
	cells[index(p)] &= ~dir
	cells[index(neighbor)] &= ~OPPOSITE[dir]
