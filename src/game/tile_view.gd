class_name TileView
extends Control
## Dibujo procedural de una ficha (placeholder hasta tener el arte final).
## Vertical: `first_value` arriba. Horizontal: `first_value` a la izquierda.

signal clicked(view: TileView, button_index: int)

enum State { NORMAL, STAGED, MARKED, GHOST }

const LONG := 42.0
const SHORT := 22.0
const COLOR_EDGE := Color("2b1d14")
const COLOR_PIP := Color("1d1410")
const FACE_COLORS := {
	Tile.Enhancement.NONE: Color("f1e6cf"),
	Tile.Enhancement.GOLD: Color("f3d27a"),
	Tile.Enhancement.GLASS: Color("c4e6f0"),
	Tile.Enhancement.FIRE: Color("f4b183"),
	Tile.Enhancement.STONE: Color("b9b4aa"),
}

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
var first_value: int
var second_value: int
var horizontal := false
var state: State = State.NORMAL:
	set(value):
		state = value
		modulate.a = 0.6 if state == State.GHOST else 1.0
		queue_redraw()
## Número de orden que se muestra arriba cuando la ficha está elegida para jugar.
var order: int = 0
var flash: float = 0.0:
	set(value):
		flash = value
		queue_redraw()
var _hover := false


func setup(p_tile: Tile, p_horizontal: bool = false, p_first: int = -1, interactive: bool = false) -> TileView:
	tile = p_tile
	horizontal = p_horizontal
	first_value = p_first if p_first >= 0 else tile.a
	second_value = tile.other(first_value)
	var s := Vector2(LONG, SHORT) if horizontal else Vector2(SHORT, LONG)
	custom_minimum_size = s
	size = s
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	if interactive:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func(): _hover = true; queue_redraw())
		mouse_exited.connect(func(): _hover = false; queue_redraw())
		tooltip_text = _tooltip()
	return self


func _tooltip() -> String:
	var names := {
		Tile.Enhancement.GOLD: "Dorada: +$3 al jugarla",
		Tile.Enhancement.GLASS: "Cristal: ×1.5 Mult",
		Tile.Enhancement.FIRE: "Fuego: +4 Mult",
		Tile.Enhancement.STONE: "Piedra: +30 Fichas",
	}
	var text := "%s · %d puntos" % [tile, tile.pips()]
	if names.has(tile.enhancement):
		text += "\n" + names[tile.enhancement]
	return text


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		clicked.emit(self, event.button_index)
		accept_event()


func _draw() -> void:
	if tile == null:
		return
	var rect := Rect2(Vector2.ZERO, size)
	if not horizontal:
		if state == State.STAGED:
			rect.position.y -= 8
		elif _hover:
			rect.position.y -= 3
	# Sombra
	draw_rect(Rect2(rect.position + Vector2(2, 2), rect.size), Color(0, 0, 0, 0.35))
	var edge := COLOR_EDGE
	match state:
		State.STAGED:
			edge = UI.ACCENT
		State.MARKED:
			edge = UI.MULT
	draw_rect(rect, edge)
	var inner := rect.grow(-1)
	if state == State.MARKED:
		inner = rect.grow(-2)
	draw_rect(inner, FACE_COLORS.get(tile.enhancement, FACE_COLORS[Tile.Enhancement.NONE]))
	# Brillo superior
	draw_rect(Rect2(inner.position, Vector2(inner.size.x, 1)), Color(1, 1, 1, 0.5))

	if horizontal:
		var mid_x := rect.position.x + rect.size.x / 2.0
		draw_line(Vector2(mid_x, rect.position.y + 3), Vector2(mid_x, rect.end.y - 3), COLOR_EDGE, 1.0)
		var half := Vector2(rect.size.x / 2.0, rect.size.y)
		_draw_half(first_value, Rect2(rect.position, half))
		_draw_half(second_value, Rect2(rect.position + Vector2(half.x, 0), half))
	else:
		var mid_y := rect.position.y + rect.size.y / 2.0
		draw_line(Vector2(rect.position.x + 3, mid_y), Vector2(rect.end.x - 3, mid_y), COLOR_EDGE, 1.0)
		var half := Vector2(rect.size.x, rect.size.y / 2.0)
		_draw_half(first_value, Rect2(rect.position, half))
		_draw_half(second_value, Rect2(rect.position + Vector2(0, half.y), half))

	if flash > 0.0:
		draw_rect(rect, Color(1, 1, 1, flash * 0.8))
	if state == State.STAGED and order > 0:
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(7, -3), str(order),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UI.ACCENT)


func _draw_half(value: int, area: Rect2) -> void:
	if not PIP_LAYOUT.has(value):
		draw_string(ThemeDB.fallback_font, area.get_center() + Vector2(-4, 4), str(value),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, COLOR_PIP)
		return
	var pad := 4.0
	var cell := (area.size - Vector2(pad, pad) * 2) / 3.0
	for idx in PIP_LAYOUT[value]:
		var col: int = idx % 3
		var row: int = idx / 3
		var center := area.position + Vector2(pad, pad) + cell * Vector2(col + 0.5, row + 0.5)
		draw_rect(Rect2(center - Vector2(1, 1), Vector2(2, 2)), COLOR_PIP)


## Destello blanco (al puntuar).
func blink() -> void:
	flash = 1.0
	create_tween().tween_property(self, "flash", 0.0, 0.3)
	UI.pop(self, 1.2)
