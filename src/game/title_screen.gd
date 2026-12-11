class_name TitleScreen
extends Control
## Pantalla de inicio nueva: una lámpara que se hamaca sobre el paño, el logo armado con fichas
## de dominó que caen una por una y cada tanto se van volteando en cadena (efecto dominó), y el
## "Capo de la noche": un Capo distinto cada vez, sentado a la derecha, que te habla.
## El menú (botones) lo arma main.gd y se lo pasa armado. La pantalla anterior sigue en
## Opciones como "Inicio clásico".

const LETTERS := "DOMINOOM"
const TILE_W := 40
const TILE_H := 54
const GAP := 4
const LOGO_Y := 24.0

var menu: Control
var _letters: Array[Control] = []
var _lamp: Node2D
var _cone: Polygon2D
var _time := 0.0
var _next_wave := 5.0
var _capo_id := ""
var _capo_pic: TextureRect
var _talk: CapoTalk
var _next_talk := 3.5


func setup(p_menu: Control) -> TitleScreen:
	menu = p_menu
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_lamp()
	_build_logo()
	var tag := UI.label("dominó, apuestas y humo - un roguelite de fichas", UI.SMALL, Pal.CHALK_DIM,
			HORIZONTAL_ALIGNMENT_CENTER)
	tag.position = Vector2(0, LOGO_Y + TILE_H + 10)
	tag.size = Vector2(640, 16)
	tag.modulate.a = 0.0
	add_child(tag)
	create_tween().tween_property(tag, "modulate:a", 1.0, 0.5).set_delay(0.9)
	_build_menu()
	_build_capo()
	var foot := UI.label("v%s" % ProjectSettings.get_setting("application/config/version", "0.3"), UI.SMALL,
			Color(Pal.CHALK, 0.3), HORIZONTAL_ALIGNMENT_RIGHT)
	foot.position = Vector2(560, 340)
	foot.size = Vector2(74, 14)
	add_child(foot)


# ---------------------------------------------------------------- lámpara

func _build_lamp() -> void:
	_lamp = Node2D.new()
	_lamp.position = Vector2(320, -6)
	add_child(_lamp)
	# Cono de luz (se dibuja primero: queda detrás de la pantalla de la lámpara)
	_cone = Polygon2D.new()
	_cone.polygon = PackedVector2Array([Vector2(-9, 22), Vector2(9, 22), Vector2(150, 250), Vector2(-150, 250)])
	_cone.vertex_colors = PackedColorArray([Color(1, 0.9, 0.6, 0.2), Color(1, 0.9, 0.6, 0.2),
			Color(1, 0.85, 0.5, 0.0), Color(1, 0.85, 0.5, 0.0)])
	_lamp.add_child(_cone)
	var cord := ColorRect.new()
	cord.color = Pal.INK
	cord.position = Vector2(-1, -40)
	cord.size = Vector2(2, 50)
	_lamp.add_child(cord)
	var shade := Polygon2D.new()
	shade.polygon = PackedVector2Array([Vector2(-5, 8), Vector2(5, 8), Vector2(12, 21), Vector2(-12, 21)])
	shade.color = Pal.GOLD_DARK
	_lamp.add_child(shade)
	var rim := ColorRect.new()
	rim.color = Pal.GOLD
	rim.position = Vector2(-12, 20)
	rim.size = Vector2(24, 2)
	_lamp.add_child(rim)
	var bulb := ColorRect.new()
	bulb.color = Pal.GOLD_LIGHT
	bulb.position = Vector2(-4, 22)
	bulb.size = Vector2(8, 3)
	_lamp.add_child(bulb)


# ---------------------------------------------------------------- logo de fichas

static var _tile_tex: Texture2D


## Ficha de marfil lisa (sin puntos) para escribir una letra encima.
static func _letter_tile() -> Texture2D:
	if _tile_tex:
		return _tile_tex
	var look: Dictionary = PixelArt.TILE_LOOKS[Tile.Enhancement.NONE]
	var img := Image.create_empty(TILE_W, TILE_H, false, Image.FORMAT_RGBA8)
	for y in TILE_H:
		for x in TILE_W:
			var corner := (x == 0 or x == TILE_W - 1) and (y == 0 or y == TILE_H - 1)
			if corner:
				continue
			var c: Color = look["face"]
			if x == 0 or y == 0 or x == TILE_W - 1 or y == TILE_H - 1:
				c = look["outline"]
			elif y >= TILE_H - 5:
				c = look["side"] if y < TILE_H - 2 else look["side_dark"]
			elif y == 1 or x == 1:
				c = look["hl"]
			elif x == TILE_W - 2 or y == TILE_H - 6:
				c = look["shade"]
			img.set_pixel(x, y, c)
	_tile_tex = ImageTexture.create_from_image(img)
	return _tile_tex


func _build_logo() -> void:
	var total := LETTERS.length() * TILE_W + (LETTERS.length() - 1) * GAP
	var x := (640 - total) / 2.0
	for i in LETTERS.length():
		var holder := Control.new()
		holder.size = Vector2(TILE_W, TILE_H)
		holder.pivot_offset = Vector2(TILE_W / 2.0, TILE_H)
		holder.position = Vector2(x, LOGO_Y)
		holder.set_meta("home", holder.position)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var shadow := ColorRect.new()
		shadow.color = Color(0, 0, 0, 0.4)
		shadow.position = Vector2(3, 4)
		shadow.size = Vector2(TILE_W, TILE_H - 1)
		holder.add_child(shadow)
		var t := TextureRect.new()
		t.texture = _letter_tile()
		holder.add_child(t)
		# las dos O del medio, en rojo: el "doom" del nombre
		var red := i == 5 or i == 6
		var l := UI.label(LETTERS[i], 48, Pal.MULT if red else Pal.INK, HORIZONTAL_ALIGNMENT_CENTER)
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.position = Vector2(0, 2)
		l.size = Vector2(TILE_W, TILE_H - 8)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		holder.add_child(l)
		add_child(holder)
		_letters.append(holder)
		# Caen una por una desde arriba
		holder.position.y = -60.0 - i * 6
		holder.rotation = randf_range(-0.5, 0.5)
		var tw := holder.create_tween().set_parallel(true)
		var delay := 0.15 + i * 0.09
		tw.tween_property(holder, "position:y", LOGO_Y, 0.42).set_delay(delay).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tw.tween_property(holder, "rotation", 0.0, 0.35).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		get_tree().create_timer(delay + 0.2).timeout.connect(func(): Sfx.play("clack", 1.0 + i * 0.03, -4.0))
		x += TILE_W + GAP
	get_tree().create_timer(1.15).timeout.connect(func():
		Fx.shake(2.0, 0.15)
		Sfx.play("total", 0.8, -6.0))


## Efecto dominó: cada ficha se inclina contra la siguiente y vuelve, en cadena.
func _wave() -> void:
	for i in _letters.size():
		var h := _letters[i]
		var tw := h.create_tween()
		tw.tween_interval(i * 0.08)
		tw.tween_property(h, "rotation", 0.22, 0.09).set_ease(Tween.EASE_IN)
		tw.tween_callback(func(): Sfx.play("clack", 1.25 + i * 0.04, -12.0))
		tw.tween_property(h, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------- menú

func _build_menu() -> void:
	var board := PanelContainer.new()
	board.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE, 8))
	board.position = Vector2(46, 128)
	board.custom_minimum_size = Vector2(196, 0)
	add_child(board)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	board.add_child(v)
	menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(menu)
	board.modulate.a = 0.0
	board.position.x -= 30
	var tw := board.create_tween().set_parallel(true)
	tw.tween_property(board, "modulate:a", 1.0, 0.35).set_delay(0.6)
	tw.tween_property(board, "position:x", 46.0, 0.4).set_delay(0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------- el Capo de la noche

func _build_capo() -> void:
	var ids := Catalog.capo_ids()
	_capo_id = ids[randi_range(0, ids.size() - 1)]
	var capo := Catalog.create_capo(_capo_id)
	var base := Vector2(462, 150)
	# Mesita con el retrato grande y un cartel con el nombre
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SMOKE.darkened(0.3), 6))
	frame.position = base
	frame.mouse_filter = Control.MOUSE_FILTER_STOP
	frame.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_child(frame)
	_capo_pic = TextureRect.new()
	_capo_pic.texture = PixelArt.icon(_capo_id)
	_capo_pic.custom_minimum_size = Vector2(96, 96)
	_capo_pic.stretch_mode = TextureRect.STRETCH_SCALE
	_capo_pic.pivot_offset = Vector2(48, 96)
	frame.add_child(_capo_pic)
	frame.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and not _talk.is_talking():
			_talk.say_moment("azar"))
	var plate := UI.panel(Pal.CHARCOAL, 3, Pal.GOLD, 1)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", -3)
	pv.add_child(UI.label("Capo de la noche", UI.SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	pv.add_child(UI.label(capo.display_name, UI.SMALL, Pal.NEON_PINK, HORIZONTAL_ALIGNMENT_CENTER))
	plate.add_child(pv)
	plate.position = base + Vector2(-10, 116)
	plate.custom_minimum_size = Vector2(132, 0)
	add_child(plate)
	frame.modulate.a = 0.0
	plate.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(frame, "modulate:a", 1.0, 0.4).set_delay(1.0)
	tw.tween_property(plate, "modulate:a", 1.0, 0.4).set_delay(1.1)
	# Globo de diálogo a la izquierda del retrato (sin su retrato chico)
	_talk = CapoTalk.new().setup(_capo_id, false)
	_talk.show_portrait = false
	_talk.position = Vector2(base.x - 10, base.y + 4)
	_talk.right_aligned = true
	_talk.max_width = 172.0
	_talk.syllable.connect(func(angry: bool):
		_capo_pic.scale = Vector2(1.0, 1.05 if angry else 1.025)
		create_tween().tween_property(_capo_pic, "scale", Vector2.ONE, 0.07))
	add_child(_talk)


func _process(delta: float) -> void:
	_time += delta
	if _lamp:
		_lamp.rotation = sin(_time * 0.9) * 0.05
		_cone.modulate.a = 0.85 + sin(_time * 7.3) * 0.04 + sin(_time * 2.1) * 0.05
	for i in _letters.size():
		var h := _letters[i]
		if h.position.y >= LOGO_Y - 0.5 or _time > 1.6:
			h.position.y = LOGO_Y + roundf(sin(_time * 2.0 - i * 0.5) * 1.5)
	_next_wave -= delta
	if _next_wave <= 0.0:
		_next_wave = randf_range(6.0, 9.0)
		_wave()
	if _talk:
		_next_talk -= delta
		if _next_talk <= 0.0 and not _talk.is_talking():
			_next_talk = randf_range(9.0, 15.0)
			_talk.say_moment("intro" if _time < 5.0 else "azar")
