class_name CapoTalk
extends Control
## El Capo habla: retrato que asoma, globo de diálogo que se escribe letra por letra y balbuceo
## (ruiditos sin palabras, cada Capo con su timbre y su tono). No traba el juego: se puede seguir
## jugando mientras habla, y un clic en el globo lo cierra.
## Las frases salen de CapoFrases (data/capo_frases.gd), con sus marcas:
##   ~~texto~~ se le escapa: aparece tachado y borroso, escrito a los apurones
##   *texto*   gesto: en gris y sin balbuceo

signal finished
## Cada sílaba de balbuceo (para que quien muestre al Capo lo haga "hablar").
signal syllable(angry: bool)

## Ancho máximo del globo antes de partir el texto en varias líneas.
var max_width := 210.0

var capo_id := ""
## El retrato va a la izquierda del globo (true) o a la derecha.
var portrait_left := true
## Muestra su propio retrato chico al lado del globo.
var show_portrait := true
## La posición marca el borde derecho (el globo crece hacia la izquierda).
var right_aligned := false
var _slide := 0.0
var _row: HBoxContainer

var _portrait: TextureRect
var _bubble: PanelContainer
var _text: RichTextLabel
var _kinds: Array[int] = []  # por letra visible: 0 normal, 1 se le escapa, 2 gesto
var _shown := 0.0
var _total := 0
var _talking := false
var _hold := 0.0
var _voice: Array = []
var _syllable := 0
var _tween: Tween
## Pausa en la escritura (después de lo que se le escapó, antes del "ups").
var _pause := 0.0


func setup(p_capo_id: String, p_portrait_left: bool = true) -> CapoTalk:
	capo_id = p_capo_id
	portrait_left = p_portrait_left
	_voice = CapoFrases.voice(capo_id)
	return self


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_row = row
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", PixelArt.panel_style(Pal.SMOKE.darkened(0.35), Pal.INK, 2, 2))
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_portrait = TextureRect.new()
	_portrait.texture = PixelArt.icon(capo_id)
	_portrait.custom_minimum_size = Vector2(48, 48)
	_portrait.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(_portrait)
	_bubble = PanelContainer.new()
	_bubble.add_theme_stylebox_override("panel", PixelArt.panel_style(Pal.IVORY, Pal.INK, 2, 5))
	_bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	_bubble.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_bubble.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_bubble.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			skip())
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.scroll_active = false
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(60, 0)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_text.add_theme_font_override("normal_font", UI.font())
	_text.add_theme_font_size_override("normal_font_size", UI.SMALL)
	_text.add_theme_color_override("default_color", Pal.INK)
	_text.install_effect(RantFx.new())
	_bubble.add_child(_text)
	if not show_portrait:
		row.add_child(_bubble)
		frame.queue_free()
	elif portrait_left:
		row.add_child(frame)
		row.add_child(_bubble)
	else:
		row.add_child(_bubble)
		row.add_child(frame)
	visible = false


## Dice una frase del momento pedido. Devuelve false si el Capo no tiene nada para decir.
func say_moment(moment: String) -> bool:
	var line := CapoFrases.pick(capo_id, moment)
	if line == "":
		return false
	say(line)
	return true


func say(line: String) -> void:
	_build_text(line)
	_shown = 0.0
	_syllable = 0
	_talking = true
	_hold = 1.4 + _total * 0.035
	visible = true
	modulate.a = 1.0
	if _tween:
		_tween.kill()
	# Asoma de costado con un rebote
	_slide = -16.0 if portrait_left else 16.0
	_row.modulate.a = 0.0
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(self, "_slide", 0.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_row, "modulate:a", 1.0, 0.12)


func is_talking() -> bool:
	return visible


## Termina de escribir de golpe; si ya estaba escrito, se va.
func skip() -> void:
	if _talking:
		_shown = _total
		_text.visible_characters = -1
		_talking = false
		_hold = minf(_hold, 1.2)
	else:
		_hold = 0.0


func _build_text(line: String) -> void:
	var bb := ""
	_kinds.clear()
	var i := 0
	var mode := 0
	while i < line.length():
		if line.substr(i, 2) == "~~":
			if mode == 1:
				bb += "[/borroso][/s][/color]"
				mode = 0
			else:
				bb += "[color=#9e2a2b][s][borroso]"
				mode = 1
			i += 2
			continue
		var ch := line[i]
		if ch == "*" and mode != 1:
			if mode == 2:
				bb += "[/color]"
				mode = 0
			else:
				bb += "[color=#6a6a70]"
				mode = 2
			i += 1
			continue
		bb += "[lb]" if ch == "[" else ch
		_kinds.append(mode)
		i += 1
	if mode == 1:
		bb += "[/borroso][/s][/color]"
	elif mode == 2:
		bb += "[/color]"
	_text.text = bb
	_total = _kinds.size()
	_text.visible_characters = 0
	# Ancho: crece con el texto hasta MAX_W, después hace varias líneas
	var f := UI.font()
	var w := f.get_string_size(line.replace("~~", "").replace("*", ""), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.SMALL).x
	_text.custom_minimum_size.x = clampf(w + 4, 40, max_width)
	_text.size.x = _text.custom_minimum_size.x


func _process(delta: float) -> void:
	if not visible:
		return
	_row.reset_size()
	_row.position = Vector2(roundf(_slide - (_row.size.x if right_aligned else 0.0)), 0)
	if _talking:
		if _pause > 0.0:
			_pause -= delta
			return
		var idx := clampi(int(_shown), 0, maxi(_total - 1, 0))
		var kind: int = _kinds[idx] if _total > 0 else 0
		# Lo que se le escapa sale atropellado; los gestos, sin apuro
		var speed := 34.0 if kind == 0 else (75.0 if kind == 1 else 28.0)
		var before := int(_shown)
		_shown += delta * speed * Settings.game_speed
		var now := mini(int(_shown), _total)
		for c in range(before, now):
			_on_letter(c)
			# Terminó de escaparse el enojo: silencio incómodo y recién después el "ups"
			if _kinds[c] == 1 and c + 1 < _total and _kinds[c + 1] != 1:
				now = c + 1
				_shown = float(now)
				_pause = 0.8
				break
		_text.visible_characters = now
		if now >= _total:
			_talking = false
		return
	_hold -= delta
	if _hold <= 0.0 and modulate.a >= 1.0:
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.25)
		tw.tween_callback(func():
			visible = false
			modulate.a = 1.0
			finished.emit())
		_hold = 999.0


## Balbuceo: una sílaba cada dos letras (no en gestos, espacios ni signos).
func _on_letter(c: int) -> void:
	if c >= _kinds.size() or _kinds[c] == 2:
		return
	var plain := _text.get_parsed_text()
	if c >= plain.length():
		return
	var ch := plain[c]
	if ch == " " or ".,;:!?¡¿-…'\"()".contains(ch):
		return
	_syllable += 1
	if _syllable % 2 != 0:
		return
	var vowels: String = _voice[2]
	var vowel := vowels[randi_range(0, vowels.length() - 1)]
	var angry: bool = _kinds[c] == 1
	var pitch: float = float(_voice[1]) * (1.25 if angry else 1.0) * randf_range(0.92, 1.1)
	Sfx.voice(_voice[0], pitch, vowel, -2.0 if angry else -6.0)
	syllable.emit(angry)
	if not show_portrait:
		return
	# Boca que se mueve: el retrato da un saltito
	_portrait.pivot_offset = Vector2(24, 48)
	_portrait.scale = Vector2(1.0, 1.06 if angry else 1.03)
	create_tween().tween_property(_portrait, "scale", Vector2.ONE, 0.06)
