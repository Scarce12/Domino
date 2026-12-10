class_name TileView
extends Control
## Dibujo procedural de una ficha (placeholder hasta tener el arte final).
## Vertical: mitad `a` arriba, mitad `b` abajo.

const TILE_SIZE := Vector2(22, 42)
const COLOR_FACE := Color("f1e6cf")
const COLOR_EDGE := Color("2b1d14")
const COLOR_PIP := Color("1d1410")
const COLOR_SELECTED := Color("ffcf4a")

## Posiciones de los puntos en una grilla de 3×3 (índices 0..8) para valores 0..9.
const PIP_LAYOUT := {
	0: [],
	1: [4],
	2: [0, 8],
	3: [0, 4, 8],
	4: [0, 2, 6, 8],
	5: [0, 2, 4, 6, 8],
	6: [0, 2, 3, 5, 6, 8],
	7: [0, 2, 3, 4, 5, 6, 8],
	8: [0, 1, 2, 3, 5, 6, 7, 8],
	9: [0, 1, 2, 3, 4, 5, 6, 7, 8],
}

var tile: Tile
var selected := false:
	set(value):
		selected = value
		queue_redraw()


func _init(p_tile: Tile = null) -> void:
	tile = p_tile
	custom_minimum_size = TILE_SIZE
	size = TILE_SIZE


func _draw() -> void:
	if tile == null:
		return
	var rect := Rect2(Vector2.ZERO, TILE_SIZE)
	var lift := Vector2(0, -4) if selected else Vector2.ZERO
	rect.position += lift
	draw_rect(rect, COLOR_SELECTED if selected else COLOR_EDGE)
	draw_rect(rect.grow(-1), COLOR_FACE)
	var mid_y := rect.position.y + rect.size.y / 2.0
	draw_line(Vector2(rect.position.x + 3, mid_y), Vector2(rect.end.x - 3, mid_y), COLOR_EDGE, 1.0)
	var half := Vector2(rect.size.x, rect.size.y / 2.0)
	_draw_half(tile.a, Rect2(rect.position, half))
	_draw_half(tile.b, Rect2(rect.position + Vector2(0, half.y), half))


func _draw_half(value: int, area: Rect2) -> void:
	if not PIP_LAYOUT.has(value):
		draw_string(ThemeDB.fallback_font, area.position + Vector2(5, 15), str(value),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COLOR_PIP)
		return
	var cell := Vector2((area.size.x - 6) / 3.0, (area.size.y - 6) / 3.0)
	for idx in PIP_LAYOUT[value]:
		var col: int = idx % 3
		var row: int = idx / 3
		var center := area.position + Vector2(3, 3) + cell * Vector2(col + 0.5, row + 0.5)
		draw_rect(Rect2(center - Vector2(1, 1), Vector2(2, 2)), COLOR_PIP)
