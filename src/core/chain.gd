class_name Chain
extends RefCounted
## La cadena de fichas sobre la mesa. Tiene dos extremos abiertos: izquierdo y derecho.

enum Side { LEFT, RIGHT }

## Fichas en orden de izquierda a derecha.
var tiles: Array[Tile] = []
var left_end: int = -1
var right_end: int = -1


func is_empty() -> bool:
	return tiles.is_empty()


func size() -> int:
	return tiles.size()


func end_value(side: int) -> int:
	return left_end if side == Side.LEFT else right_end


func can_place(tile: Tile, side: int) -> bool:
	if is_empty():
		return true
	return tile.has(end_value(side))


## True si la ficha encaja en al menos un extremo.
func fits_anywhere(tile: Tile) -> bool:
	return can_place(tile, Side.LEFT) or can_place(tile, Side.RIGHT)


## Coloca la ficha y devuelve [valor_de_conexión, nuevo_extremo].
## En una mesa vacía, la mitad `a` se considera la "interior": queda del lado contrario a `side`.
## Devuelve [] si la jugada es ilegal.
func place(tile: Tile, side: int) -> Array[int]:
	if is_empty():
		tiles.append(tile)
		if side == Side.RIGHT:
			left_end = tile.a
			right_end = tile.b
			return [tile.a, tile.b]
		left_end = tile.b
		right_end = tile.a
		return [tile.a, tile.b]

	if not can_place(tile, side):
		return []
	var connect := end_value(side)
	var new_end := tile.other(connect)
	if side == Side.LEFT:
		tiles.push_front(tile)
		left_end = new_end
	else:
		tiles.push_back(tile)
		right_end = new_end
	return [connect, new_end]


## Saca la ficha de una punta (la usa El Barrendero) y devuelve la ficha sacada, o null.
func remove_end(side: int) -> Tile:
	if is_empty():
		return null
	var t: Tile
	if side == Side.LEFT:
		t = tiles.pop_front()
		left_end = t.other(left_end)
	else:
		t = tiles.pop_back()
		right_end = t.other(right_end)
	if is_empty():
		left_end = -1
		right_end = -1
	return t


func clone() -> Chain:
	var c := Chain.new()
	c.tiles = tiles.duplicate()
	c.left_end = left_end
	c.right_end = right_end
	return c
