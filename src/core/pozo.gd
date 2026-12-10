class_name Pozo
extends RefCounted
## El pozo: fichas boca abajo de las que se roba durante una ronda.

var tiles: Array[Tile] = []
var _rng: RandomNumberGenerator


func _init(p_tiles: Array[Tile], rng: RandomNumberGenerator) -> void:
	tiles = p_tiles.duplicate()
	_rng = rng
	RunRng.shuffle(tiles, _rng)


## Juego estándar "doble-N": todas las combinaciones 0..max_pip (doble-seis = 28 fichas).
static func standard_set(max_pip: int = 6) -> Array[Tile]:
	var result: Array[Tile] = []
	for i in range(max_pip + 1):
		for j in range(i, max_pip + 1):
			result.append(Tile.new(i, j))
	return result


func size() -> int:
	return tiles.size()


func is_empty() -> bool:
	return tiles.is_empty()


## Roba hasta `count` fichas (menos si el pozo se vacía).
func draw(count: int) -> Array[Tile]:
	var drawn: Array[Tile] = []
	for i in range(count):
		if tiles.is_empty():
			break
		drawn.append(tiles.pop_back())
	return drawn


## Devuelve fichas al fondo del pozo (se roban al final).
func put_bottom(returned: Array[Tile]) -> void:
	for t in returned:
		tiles.push_front(t)
