extends Control
## Flujo del juego: título - ronda - cobro - tienda - ronda … - victoria o derrota.
## También maneja el fondo animado, el filtro CRT, el temblor de pantalla, la pausa y las opciones.

const BG_SHADER := preload("res://assets/shaders/background.gdshader")
const CRT_SHADER := preload("res://assets/shaders/crt.gdshader")

var run: RunState
var _stage: Control
var _screen: Control
var _overlay: Control
var _crt: ColorRect
var _shake_strength := 0.0
var _shake_time := 0.0
var _bg_material: ShaderMaterial


func _ready() -> void:
	theme = UI.make_theme()
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_material = ShaderMaterial.new()
	_bg_material.shader = BG_SHADER
	bg.material = _bg_material
	_bg_material.set_shader_parameter("intensity", 1.0)
	add_child(bg)

	_stage = Control.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_crt = ColorRect.new()
	_crt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = CRT_SHADER
	_crt.material = m
	layer.add_child(_crt)

	Fx.shaker = self
	Settings.changed.connect(_apply_settings)
	_apply_settings()
	Sfx.play_music()
	_show_title()


func _apply_settings() -> void:
	_crt.visible = Settings.crt


func shake(strength: float, duration: float) -> void:
	_shake_strength = maxf(_shake_strength, strength)
	_shake_time = maxf(_shake_time, duration)


func _process(delta: float) -> void:
	if _shake_time > 0.0:
		_shake_time -= delta
		var s := _shake_strength * clampf(_shake_time / 0.25, 0.0, 1.0)
		_stage.position = Vector2(randf_range(-s, s), randf_range(-s, s)).round()
		if _shake_time <= 0.0:
			_shake_strength = 0.0
			_stage.position = Vector2.ZERO


func _set_screen(node: Control) -> void:
	_close_overlay()
	if _screen:
		_screen.queue_free()
	_screen = node
	_stage.add_child(node)
	# Transición: la pantalla nueva entra con un fundido rápido
	node.modulate.a = 0.0
	node.create_tween().tween_property(node, "modulate:a", 1.0, Settings.t(0.18))


func _bg_intensity(value: float) -> void:
	create_tween().tween_method(func(v: float): _bg_material.set_shader_parameter("intensity", v),
			_bg_material.get_shader_parameter("intensity"), value, 0.6)


# ---------------------------------------------------------------- título

func _show_title() -> void:
	_bg_intensity(1.4)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Fichas que caen despacio detrás del título
	var rain := Control.new()
	rain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(rain)
	for i in 14:
		_falling_tile(rain, randf() * 360.0)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(v)

	var logo_holder := Control.new()
	logo_holder.custom_minimum_size = Vector2(0, 72)
	v.add_child(logo_holder)
	var logo := UI.label("DOMINOOM", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	logo.add_theme_color_override("font_outline_color", Pal.MULT_DARK)
	logo.add_theme_constant_override("outline_size", 4)
	logo.add_theme_color_override("font_shadow_color", Pal.INK)
	logo.add_theme_constant_override("shadow_offset_x", 2)
	logo.add_theme_constant_override("shadow_offset_y", 2)
	logo_holder.add_child(logo)
	logo.reset_size()
	logo.scale = Vector2(2, 2)
	logo.position = Vector2(roundf(320 - logo.size.x), 4)
	logo.pivot_offset = logo.size / 2.0
	var tw := logo.create_tween().set_loops()
	tw.tween_property(logo, "position:y", 0.0, 1.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(logo, "position:y", 6.0, 1.4).set_trans(Tween.TRANS_SINE)
	v.add_child(UI.label("dominó, apuestas y humo - un roguelite de fichas", UI.SMALL, Pal.CHALK_DIM,
			HORIZONTAL_ALIGNMENT_CENTER))

	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 4)
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(menu)
	var saved := SaveGame.load_run()
	if not saved.is_empty():
		var cont := UI.button("Continuar (mesa %d)" % saved["run"].mesa, Pal.CHIPS)
		cont.custom_minimum_size = Vector2(170, 26)
		cont.pressed.connect(func(): _continue_run(saved))
		menu.add_child(cont)
	var play := UI.button("Nueva partida", Pal.ORANGE)
	play.custom_minimum_size = Vector2(170, 26)
	menu.add_child(play)
	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 4)
	seed_row.add_child(UI.label("Semilla", UI.SMALL, Pal.CHALK_DIM))
	var seed_input := LineEdit.new()
	seed_input.placeholder_text = "al azar"
	seed_input.custom_minimum_size = Vector2(110, 0)
	seed_input.max_length = 12
	seed_row.add_child(seed_input)
	menu.add_child(seed_row)
	var options := UI.button("Opciones", Pal.GRAY_DARK)
	options.pressed.connect(_show_options)
	menu.add_child(options)
	var quit := UI.button("Salir", Pal.GRAY_DARK)
	quit.pressed.connect(func(): get_tree().quit())
	menu.add_child(quit)
	play.pressed.connect(func():
		var s := seed_input.text.strip_edges().to_upper()
		_start_run(s if s != "" else RunState.random_seed()))
	seed_input.text_submitted.connect(func(_t): play.pressed.emit())

	var foot := UI.label("v0.2 - Fase 2", UI.SMALL, Color(Pal.CHALK, 0.3), HORIZONTAL_ALIGNMENT_RIGHT)
	foot.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	foot.position = Vector2(560, 340)
	foot.size = Vector2(74, 14)
	screen.add_child(foot)
	_set_screen(screen)


func _falling_tile(parent: Control, start_y: float) -> void:
	var a := randi_range(0, 6)
	var b := randi_range(0, 6)
	var tex := PixelArt.tile(a, b, [0, 0, 0, 1, 2, 3].pick_random(), false)
	var t := TextureRect.new()
	t.texture = tex
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = Color(1, 1, 1, randf_range(0.18, 0.4))
	t.position = Vector2(randf_range(0, 620), start_y - 50)
	t.pivot_offset = tex.get_size() / 2.0
	t.rotation = randf_range(-0.6, 0.6)
	parent.add_child(t)
	var dur := randf_range(9.0, 16.0) * (410.0 - t.position.y) / 410.0
	var tw := t.create_tween().set_parallel(true)
	tw.tween_property(t, "position:y", 370.0, dur)
	tw.tween_property(t, "rotation", t.rotation + randf_range(-1.5, 1.5), dur)
	tw.chain().tween_callback(func():
		t.queue_free()
		if is_instance_valid(parent):
			_falling_tile(parent, 0.0))


func _start_run(seed_text: String) -> void:
	run = RunState.new(seed_text)
	Sfx.play("shuffle")
	_show_round()


func _continue_run(saved: Dictionary) -> void:
	run = saved["run"]
	if saved["phase"] == "shop":
		_show_shop()
	else:
		_show_round()


# ---------------------------------------------------------------- flujo

func _show_round() -> void:
	_bg_intensity(1.0)
	SaveGame.save(run, "round")
	var s := RoundScreen.new().setup(run)
	s.round_finished.connect(_on_round_finished)
	_set_screen(s)


func _on_round_finished(won: bool) -> void:
	if not won:
		run.fail()
		SaveGame.clear()
		_show_end()
		return
	var defeated := run.rival_name()
	var lines := run.cash_out()
	if not run.is_victory:
		SaveGame.save(run, "shop")
	else:
		SaveGame.clear()
	var next_text := "Ver resultado" if run.is_victory else "Ir a la tienda"
	_cash_out_modal("¡Le ganaste a %s!" % defeated, lines, next_text, func():
		if run.is_victory:
			_show_end()
		else:
			_show_shop())


func _show_shop() -> void:
	_bg_intensity(0.7)
	var s := ShopScreen.new().setup(run)
	s.done.connect(_show_round)
	_set_screen(s)


func _show_end() -> void:
	_bg_intensity(1.6 if run.is_victory else 0.5)
	var title := "¡GANASTE LA RUN!" if run.is_victory else "Perdiste en la mesa %d" % run.mesa
	var rows: Array = [
		["Rival", "Todos" if run.is_victory else run.rival_name()],
		["Rondas ganadas", str(run.rounds_won)],
		["Mejor jugada", UI.format_number(run.best_play)],
		["Amuletos", str(run.amuletos.size())],
		["Fichas en la colección", str(run.collection.size())],
		["Semilla", run.seed_text],
	]
	var seed_text := run.seed_text
	_modal(title, rows, "Nueva partida", func(): _start_run(RunState.random_seed()),
			"Repetir semilla", func(): _start_run(seed_text), Pal.GOLD_LIGHT if run.is_victory else Pal.MULT_LIGHT)
	var menu_btn := UI.button("Menú", Pal.GRAY_DARK)
	menu_btn.pressed.connect(_show_title)
	_overlay.find_child("Buttons", true, false).add_child(menu_btn)
	if run.is_victory:
		for i in 6:
			get_tree().create_timer(i * 0.3).timeout.connect(func():
				Fx.burst(self, Vector2(randf_range(100, 540), randf_range(60, 200)),
						[Pal.GOLD, Pal.NEON_PINK, Pal.CHIPS_LIGHT].pick_random(), 30, 150)
				Sfx.play("money", 1.0 + i * 0.1))


# ---------------------------------------------------------------- ventanas

func _new_overlay(dim: float = 0.6) -> VBoxContainer:
	_close_overlay()
	_overlay = ColorRect.new()
	(_overlay as ColorRect).color = Color(Pal.INK, dim)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	move_child(_overlay, _stage.get_index() + 1)
	if _screen:
		_screen.set_process_unhandled_input(false)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE, 12))
	p.custom_minimum_size = Vector2(280, 0)
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	p.add_child(v)
	UI.pop(p, 1.12)
	return v


func _buttons_row(v: VBoxContainer) -> HBoxContainer:
	v.add_child(HSeparator.new())
	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	v.add_child(buttons)
	return buttons


func _modal(title: String, rows: Array, button_text: String, on_press: Callable,
		alt_text: String = "", on_alt: Callable = Callable(), title_color: Color = Pal.GOLD_LIGHT) -> void:
	var v := _new_overlay()
	var t := UI.label(title, UI.BIG, title_color, HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_outline_color", Pal.INK)
	t.add_theme_constant_override("outline_size", 4)
	v.add_child(t)
	v.add_child(HSeparator.new())
	for row in rows:
		var h := HBoxContainer.new()
		var l := UI.label(row[0], UI.SMALL, Pal.CHALK_DIM)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(row[1], UI.SMALL, Pal.GOLD if row[1].begins_with("$") else Pal.CHALK))
		v.add_child(h)
	var buttons := _buttons_row(v)
	var b := UI.button(button_text, Pal.ORANGE)
	b.pressed.connect(on_press)
	buttons.add_child(b)
	if alt_text != "":
		var alt := UI.button(alt_text, Pal.CHIPS)
		alt.pressed.connect(on_alt)
		buttons.add_child(alt)


## Cobro: cada línea aparece con su moneda y se suma al total.
func _cash_out_modal(title: String, lines: Array[Dictionary], button_text: String, on_press: Callable) -> void:
	var v := _new_overlay()
	var t := UI.label(title, UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_outline_color", Pal.INK)
	t.add_theme_constant_override("outline_size", 4)
	v.add_child(t)
	v.add_child(HSeparator.new())
	var rows: Array[Control] = []
	var total := 0
	for line in lines:
		var h := HBoxContainer.new()
		var l := UI.label(line["label"], UI.SMALL, Pal.CHALK)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var amount: int = line["amount"]
		h.add_child(UI.label(("+" if amount >= 0 else "") + UI.money_text(amount), UI.SMALL,
				Pal.GOLD if amount >= 0 else Pal.MULT_LIGHT))
		h.modulate.a = 0.0
		v.add_child(h)
		rows.append(h)
		total += amount
	v.add_child(HSeparator.new())
	var total_row := HBoxContainer.new()
	var tl := UI.label("Total", UI.SMALL, Pal.CHALK_DIM)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	total_row.add_child(tl)
	var total_label := UI.label("$0", UI.BIG, Pal.GOLD)
	total_row.add_child(total_label)
	v.add_child(total_row)
	var buttons := _buttons_row(v)
	var b := UI.button(button_text, Pal.ORANGE)
	b.disabled = true
	b.pressed.connect(on_press)
	buttons.add_child(b)
	var shown := 0
	for i in rows.size():
		await get_tree().create_timer(Settings.t(0.25)).timeout
		if not is_instance_valid(rows[i]):
			return
		rows[i].modulate.a = 1.0
		UI.pop(rows[i], 1.08)
		shown += lines[i]["amount"]
		total_label.text = UI.money_text(shown)
		UI.pop(total_label, 1.2)
		Sfx.play("money", 1.0 + i * 0.08, -2.0)
	b.disabled = false
	UI.pop(b, 1.15)


func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null
	if _screen and is_instance_valid(_screen):
		_screen.set_process_unhandled_input(true)


# ---------------------------------------------------------------- pausa y opciones

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo or event.keycode != KEY_ESCAPE:
		return
	get_viewport().set_input_as_handled()
	if _overlay:
		if _overlay.has_meta("closable"):
			_close_overlay()
		return
	if _screen is RoundScreen or _screen is ShopScreen:
		_show_pause()


func _show_pause() -> void:
	var v := _new_overlay(0.7)
	_overlay.set_meta("closable", true)
	v.add_child(UI.label("PAUSA", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	v.add_child(UI.label("La partida se guarda al empezar cada ronda\ny al entrar a la tienda.", UI.SMALL,
			Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	for item in [["Seguir jugando", Pal.CHIPS, _close_overlay], ["Opciones", Pal.GRAY_DARK, _show_options],
			["Salir al menú", Pal.MULT, _show_title]]:
		var b := UI.button(item[0], item[1])
		b.pressed.connect(item[2])
		v.add_child(b)


func _show_options() -> void:
	var back_to_pause := _screen is RoundScreen or _screen is ShopScreen
	var v := _new_overlay(0.75)
	_overlay.set_meta("closable", true)
	v.add_child(UI.label("OPCIONES", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	_slider(v, "Volumen general", Settings.master_volume, func(x): Settings.master_volume = x)
	_slider(v, "Música", Settings.music_volume, func(x): Settings.music_volume = x)
	_slider(v, "Efectos", Settings.sfx_volume, func(x): Settings.sfx_volume = x)
	_toggle(v, "Filtro CRT", Settings.crt, func(x): Settings.crt = x)
	_toggle(v, "Temblor de pantalla", Settings.screen_shake, func(x): Settings.screen_shake = x)
	_toggle(v, "Pantalla completa", Settings.fullscreen, func(x): Settings.fullscreen = x)
	var speed_row := HBoxContainer.new()
	var sl := UI.label("Velocidad", UI.SMALL, Pal.CHALK)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed_row.add_child(sl)
	var speed := UI.button("x%s" % Settings.game_speed, Pal.GRAY_DARK)
	speed.custom_minimum_size = Vector2(60, 0)
	speed.pressed.connect(func():
		var speeds := [1.0, 1.5, 2.0, 3.0]
		Settings.game_speed = speeds[(speeds.find(Settings.game_speed) + 1) % speeds.size()]
		speed.text = "x%s" % Settings.game_speed
		Settings.save_settings())
	speed_row.add_child(speed)
	v.add_child(speed_row)
	var buttons := _buttons_row(v)
	var done := UI.button("Listo", Pal.ORANGE)
	done.pressed.connect(func():
		Settings.save_settings()
		if back_to_pause:
			_show_pause()
		else:
			_close_overlay())
	buttons.add_child(done)


func _slider(v: VBoxContainer, text: String, value: float, setter: Callable) -> void:
	var row := HBoxContainer.new()
	var l := UI.label(text, UI.SMALL, Pal.CHALK)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(110, 12)
	s.value_changed.connect(func(x):
		setter.call(x)
		Settings.apply()
		Sfx.play("chips", 1.0, -6.0))
	row.add_child(s)
	v.add_child(row)


func _toggle(v: VBoxContainer, text: String, value: bool, setter: Callable) -> void:
	var row := HBoxContainer.new()
	var l := UI.label(text, UI.SMALL, Pal.CHALK)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var b := UI.button("Sí" if value else "No", Pal.CHIPS if value else Pal.GRAY_DARK)
	b.custom_minimum_size = Vector2(60, 0)
	b.toggle_mode = true
	b.button_pressed = value
	b.toggled.connect(func(on: bool):
		setter.call(on)
		b.text = "Sí" if on else "No"
		for st in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(st, PixelArt.button_style(Pal.CHIPS if on else Pal.GRAY_DARK, st))
		Settings.apply())
	row.add_child(b)
	v.add_child(row)
