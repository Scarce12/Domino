class_name TouchTip
extends CanvasLayer
## En pantallas táctiles no hay "pasar el mouse por encima", así que los tooltips nunca aparecían:
## no se podía leer qué hace un amuleto. Acá, tocar algo que tiene tooltip (cartas, logros, el
## pozo...) lo muestra en un cartelito al lado. Se va con el próximo toque o solo, a los segundos.
## También se puede forzar en PC (para probarlo) con `forced`.

var forced := false

const HOLD := 6.0

var _panel: Control
var _time := 0.0


func _ready() -> void:
	layer = 90


func enabled() -> bool:
	return Touch.ENABLED or forced


func _input(event: InputEvent) -> void:
	if not enabled() or not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		hide_tip()
	else:
		# Después de que el toque llegó a su control (y por si cambió la pantalla)
		_show_for.call_deferred(event.position)


func hide_tip() -> void:
	if _panel and is_instance_valid(_panel):
		_panel.queue_free()
	_panel = null


func _process(delta: float) -> void:
	if _panel:
		_time += delta
		if _time > HOLD:
			var p := _panel
			_panel = null
			var tw := p.create_tween()
			tw.tween_property(p, "modulate:a", 0.0, 0.2)
			tw.tween_callback(p.queue_free)


func _show_for(pos: Vector2) -> void:
	var c := get_viewport().gui_get_hovered_control()
	while c and c.tooltip_text == "":
		c = c.get_parent() as Control
	if c == null or not c.is_visible_in_tree():
		return
	if c is TileView and not (c.face_down or c.locked or c.tile.enhancement != Tile.Enhancement.NONE):
		return  # las fichas comunes se tocan para jugarlas: no hace falta cartel
	var content: Control = null
	if c.has_method("_make_custom_tooltip"):
		content = c._make_custom_tooltip(c.tooltip_text)
	if content == null and c.tooltip_text.strip_edges() != "":
		var l := UI.label(c.tooltip_text, UI.SMALL, Pal.CHALK)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(170, 0)
		content = l
	if content == null:
		return
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", PixelArt.panel_style(Pal.CHARCOAL, Pal.GOLD, 1, 4))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(content)
	for n in content.find_children("*", "Control", true, false):
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.reset_size()
	# Al lado del control: arriba si hay lugar, si no abajo; siempre dentro de la pantalla
	var vs := get_viewport().get_visible_rect().size
	var r := c.get_global_rect()
	var at := Vector2(r.get_center().x - panel.size.x / 2.0, r.position.y - panel.size.y - 4)
	if at.y < 2:
		at.y = r.end.y + 4
	if at.y + panel.size.y > vs.y - 2:
		at.y = clampf(pos.y - panel.size.y - 12, 2, vs.y - panel.size.y - 2)
	at.x = clampf(at.x, 2, vs.x - panel.size.x - 2)
	panel.position = at.round()
	panel.modulate.a = 0.0
	panel.create_tween().tween_property(panel, "modulate:a", 1.0, 0.1)
	_panel = panel
	_time = 0.0
