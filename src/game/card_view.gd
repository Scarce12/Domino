class_name CardView
extends Control
## Una carta (amuleto, estampita, tiza, sobre o ficha suelta) con tooltip propio, brillo y balanceo.

signal pressed(card: CardView, button_index: int)

const SHADER := preload("res://assets/shaders/tile_fx.gdshader")

var kind := ""
var amuleto: Amuleto
var item_id := ""
var jugada := -1
var tile: Tile
var title := ""
var subtitle := ""
var body := ""
var extra := ""
var title_color := Pal.CHALK
var face: TextureRect
var idle := true
var hover_enabled := true

var _mat: ShaderMaterial
var _hover := false
var _lift := 0.0
var _phase := randf() * TAU
var _art_scale := 1


func setup_amuleto(am: Amuleto, art_scale: int = 1) -> CardView:
	kind = "amuleto"
	amuleto = am
	title = am.display_name
	subtitle = Lang.t("Amuleto %s") % Pal.RARITY_NAMES[am.rarity]
	title_color = Pal.RARITY[am.rarity].lightened(0.3)
	body = am.describe()
	_build(PixelArt.amuleto_card(am.id, am.rarity), art_scale, 4 if am.rarity >= 2 else 0)
	return self


func setup_estampita(id: String, art_scale: int = 1) -> CardView:
	kind = "estampita"
	item_id = id
	title = Estampitas.display_name(id)
	subtitle = "Estampita (consumible)"
	title_color = Pal.GOLD_LIGHT
	body = Lang.t(Estampitas.description(id))
	_build(PixelArt.estampita_card(id), art_scale, 0)
	return self


func setup_pacto(id: String, art_scale: int = 1) -> CardView:
	kind = "pacto"
	item_id = id
	var d: Dictionary = Pactos.DEFS[id]
	title = d["name"]
	subtitle = "Pacto (dura toda la run)"
	title_color = Pal.MULT_LIGHT
	body = Lang.t("%s\nA cambio: %s") % [Lang.t(d["good"]), Lang.t(d["bad"])]
	_build(PixelArt.pacto_card(id), art_scale, 0)
	return self


func setup_juego(id: String, locked: bool, art_scale: int = 1) -> CardView:
	kind = "juego"
	item_id = id
	var d: Dictionary = Juegos.DEFS[id]
	title = d["name"] if not locked else "???"
	subtitle = "Juego inicial"
	title_color = Pal.GOLD_LIGHT
	body = Lang.t(d["desc"]) if not locked else Lang.t("Para desbloquear: %s") % Lang.t(d["unlock"])
	_build(PixelArt.juego_card(id), art_scale, 0)
	if locked:
		face.self_modulate = Color(0.25, 0.25, 0.3)
	return self


func setup_tiza(p_jugada: int, levels: Dictionary, art_scale: int = 1) -> CardView:
	kind = "tiza"
	jugada = p_jugada
	var level: int = levels.get(jugada, 1)
	var base: Array = Scoring.BASE[jugada]
	title = Lang.t("Tiza: %s") % Scoring.NAMES[jugada]
	subtitle = Lang.t("Sube la jugada al nivel %d") % (level + 1)
	title_color = Pal.CHIPS_LIGHT
	body = Lang.t("%s\n+%d Fichas y +%d Mult.") % [Lang.t(Scoring.RULES[jugada]), base[2], base[3]]
	_build(PixelArt.tiza_card(jugada), art_scale, 0)
	return self


func setup_sobre(id: String, art_scale: int = 1) -> CardView:
	kind = "sobre"
	item_id = id
	title = Shop.SOBRES[id]["name"]
	subtitle = "Sobre"
	title_color = Pal.ORANGE
	body = Lang.t(Shop.SOBRES[id]["desc"])
	_build(PixelArt.sobre_card(id), art_scale, 0)
	return self


func setup_tile(t: Tile, art_scale: int = 1) -> CardView:
	kind = "tile"
	tile = t
	title = Lang.t("Ficha [%d|%d]") % [t.a, t.b]
	subtitle = "Se suma a tu colección"
	body = Lang.t("%d puntos.") % t.pips()
	match t.enhancement:
		Tile.Enhancement.GOLD:
			body += "\nDorada: +$3 al jugarla."
		Tile.Enhancement.GLASS:
			body += "\nCristal: x1.5 Mult."
		Tile.Enhancement.FIRE:
			body += "\nFuego: +4 Mult."
		Tile.Enhancement.STONE:
			body += "\nPiedra: +30 Fichas."
	var effects := {Tile.Enhancement.GOLD: 1, Tile.Enhancement.GLASS: 2, Tile.Enhancement.FIRE: 3}
	_build(PixelArt.tile(t.a, t.b, t.enhancement, false), art_scale, effects.get(t.enhancement, 0))
	return self


func setup_empty(art_scale: int = 1) -> CardView:
	kind = "empty"
	hover_enabled = false
	idle = false
	_build(PixelArt.empty_card(), art_scale, 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self


func _build(tex: Texture2D, art_scale: int, effect: int) -> void:
	_art_scale = art_scale
	face = TextureRect.new()
	face.texture = tex
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size = tex.get_size()
	face.scale = Vector2(art_scale, art_scale)
	face.pivot_offset = tex.get_size() / 2.0
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("effect", effect)
	_mat.set_shader_parameter("seed", randf() * 10.0)
	face.material = _mat
	add_child(face)
	custom_minimum_size = tex.get_size() * art_scale
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = " "
	mouse_entered.connect(func():
		_hover = true
		if hover_enabled:
			Sfx.play("hover", 1.1, -8.0))
	mouse_exited.connect(func(): _hover = false)


func _make_custom_tooltip(_for_text: String) -> Object:
	if kind == "empty":
		return null
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.add_child(UI.label(title, UI.SMALL, title_color))
	if subtitle != "":
		v.add_child(UI.label(subtitle, UI.SMALL, Pal.CHALK_DIM))
	var b := UI.label(amuleto.describe() if amuleto else body, UI.SMALL, Pal.CHALK)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(170, 0)
	v.add_child(b)
	if extra != "":
		v.add_child(UI.label(extra, UI.SMALL, Pal.GOLD))
	return v


var _touch := {}


func _gui_input(event: InputEvent) -> void:
	if Touch.ENABLED and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var b := Touch.on_input(_touch, event)
		if b >= 0:
			pressed.emit(self, b)
		accept_event()
		return
	if event is InputEventMouseButton and event.pressed:
		pressed.emit(self, event.button_index)
		accept_event()


func _process(delta: float) -> void:
	if Touch.ENABLED:
		var lb := Touch.on_process(_touch, delta)
		if lb >= 0:
			pressed.emit(self, lb)
	if face == null:
		return
	var target := (-3.0 if PixelArt.classic_cards else -5.0) if (_hover and hover_enabled) else 0.0
	_lift = lerpf(_lift, target, 1.0 - exp(-delta * 14.0))
	var sway := 0.0
	if idle:
		sway = sin(Time.get_ticks_msec() / 1000.0 * 1.3 + _phase) * 0.02
	if _hover and hover_enabled:
		if PixelArt.classic_cards:
			sway += sin(Time.get_ticks_msec() / 1000.0 * 6.0) * 0.03
		else:
			# La carta se inclina hacia el mouse y un reflejo la recorre
			var mx := clampf(get_local_mouse_position().x / maxf(size.x, 1.0), 0.0, 1.0)
			sway += (mx - 0.5) * 0.09
			_mat.set_shader_parameter("light", 1.15 - mx * 1.3)
	elif not PixelArt.classic_cards:
		_mat.set_shader_parameter("light", -1.0)
	face.rotation = lerpf(face.rotation, sway, 1.0 - exp(-delta * 8.0))
	face.position = Vector2(0, _lift).round() + (face.size * (_art_scale - 1)) / 2.0
	queue_redraw()


func _draw() -> void:
	if face and kind != "empty":
		draw_rect(Rect2(Vector2(2, 3) * _art_scale, size - Vector2(0, 2 * _art_scale)), Color(0, 0, 0, 0.35))


## Destello y rebote (cuando se activa).
func trigger() -> void:
	_mat.set_shader_parameter("flash", 0.9)
	create_tween().tween_method(func(v: float): _mat.set_shader_parameter("flash", v), 0.9, 0.0, Settings.t(0.3))
	face.scale = Vector2.ONE * _art_scale * 1.25
	create_tween().tween_property(face, "scale", Vector2.ONE * _art_scale, Settings.t(0.25)).set_trans(Tween.TRANS_BACK)
