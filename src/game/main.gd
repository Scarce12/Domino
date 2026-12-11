extends Control
## Flujo del juego: título - ronda - cobro - tienda - ronda … - victoria o derrota.
## También maneja el fondo animado, el filtro CRT, el temblor de pantalla, la pausa y las opciones.

const BG_SHADER := preload("res://assets/shaders/background.gdshader")
const CRT_SHADER := preload("res://assets/shaders/crt.gdshader")

var run: RunState
var _stage: Control
## Dónde va el escenario cuando no tiembla (centrado, respetando el notch del celular).
var _stage_base := Vector2.ZERO
## Márgenes seguros a izquierda/derecha (notch o cámara del celular), en píxeles del juego.
var _safe_left := 0.0
var _safe_right := 0.0
var _touch_tip: TouchTip
const DISSOLVE := preload("res://assets/shaders/dissolve.gdshader")
var _logo_letters: Array[Label] = []
var _logo_time := 0.0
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

	# El juego se diseña en 640x360. Con pantallas más anchas o más altas (celulares, Steam Deck)
	# el fondo y el CRT llenan todo y el escenario queda centrado, sin bordes negros.
	_stage = Control.new()
	_stage.size = Vector2(640, 360)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	get_viewport().size_changed.connect(_fit_stage)
	_touch_tip = TouchTip.new()
	add_child(_touch_tip)
	_fit_stage()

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
	Profile.achievement_unlocked.connect(_toast_achievement)
	Settings.changed.connect(_apply_settings)
	_apply_settings()
	_show_title()


## Al cerrar: soltar los cachés estáticos de texturas para salir sin fugas.
func _exit_tree() -> void:
	PixelArt._cache.clear()
	Icons._cache.clear()
	Fx.shaker = null


func _apply_settings() -> void:
	_crt.visible = Settings.crt


func shake(strength: float, duration: float) -> void:
	_shake_strength = maxf(_shake_strength, strength)
	_shake_time = maxf(_shake_time, duration)


func _process(delta: float) -> void:
	if not _logo_letters.is_empty() and is_instance_valid(_logo_letters[0]):
		_logo_time += delta
		# El ancho real de cada letra se conoce recién cuando el tema ya se aplicó: se acomoda cada cuadro
		var total := 0.0
		for letter in _logo_letters:
			total += letter.size.x * 2.0
		var x := 320.0 - total / 2.0
		for i in _logo_letters.size():
			var letter := _logo_letters[i]
			letter.position = Vector2(roundf(x), roundf(6.0 + sin(_logo_time * 2.4 - i * 0.55) * 4.0))
			x += letter.size.x * 2.0
			var phase := fmod(_logo_time, 4.5) * 5.0 - i * 0.6
			var glow := clampf(1.0 - absf(phase - 1.0), 0.0, 1.0)
			letter.modulate = Color.WHITE.lerp(Color(1.7, 1.7, 1.5), glow)
	if _shake_time > 0.0:
		_shake_time -= delta
		var s := _shake_strength * clampf(_shake_time / 0.25, 0.0, 1.0)
		_stage.position = _stage_base + Vector2(randf_range(-s, s), randf_range(-s, s)).round()
		if _shake_time <= 0.0:
			_shake_strength = 0.0
			_stage.position = _stage_base


## Calcula cuánto ancho hay (UI.W). La ronda, la tienda y el inicio usan todo ese ancho; las demás
## pantallas siguen en 640 centradas.
func _fit_stage() -> void:
	var vs := get_viewport().get_visible_rect().size
	_safe_left = 0.0
	_safe_right = 0.0
	if Touch.ENABLED:
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		if screen.x > 0 and safe.size.x > 0:
			var k := vs.x / float(screen.x)
			_safe_left = floorf(safe.position.x * k)
			_safe_right = floorf((screen.x - safe.end.x) * k)
	var usable := vs.x - _safe_left - _safe_right
	UI.W = clampf(floorf(usable / 2.0) * 2.0, 640.0, 860.0)
	_set_stage_width(_is_wide(_screen))


func _is_wide(node: Node) -> bool:
	return node is RoundScreen or node is ShopScreen or node is TitleScreen


func _set_stage_width(wide: bool) -> void:
	var w := UI.W if wide else 640.0
	# Una pantalla ya armada mantiene el ancho con el que se armó (si se cambia el tamaño de la
	# ventana en plena ronda, queda centrada en vez de desarmarse)
	if _screen and is_instance_valid(_screen) and _screen.has_meta("stage_w"):
		w = _screen.get_meta("stage_w")
	var vs := get_viewport().get_visible_rect().size
	var x := _safe_left + (vs.x - _safe_left - _safe_right - w) / 2.0
	_stage_base = Vector2(maxf(roundf(x), 0.0), roundf((vs.y - 360.0) / 2.0))
	_stage.size = Vector2(w, 360)
	_stage.position = _stage_base


func _set_screen(node: Control) -> void:
	_close_overlay()
	var dissolved := false
	if _screen:
		dissolved = _dissolve_snapshot()
		_screen.queue_free()
	_screen = node
	_touch_tip.hide_tip()
	node.set_meta("stage_w", UI.W if _is_wide(node) else 640.0)
	_set_stage_width(_is_wide(node))
	_stage.add_child(node)
	if not dissolved:
		# Primera pantalla (o sin ventana): fundido simple
		node.modulate.a = 0.0
		node.create_tween().tween_property(node, "modulate:a", 1.0, Settings.t(0.18))


## Transición: congela la última imagen de la pantalla anterior y la deshace con un tramado
## pixelado que barre en diagonal, dejando ver la pantalla nueva debajo.
func _dissolve_snapshot() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return false
	var xf := get_viewport().get_screen_transform()
	var content := Rect2i(Vector2i(xf.origin), Vector2i(get_viewport().get_visible_rect().size * xf.get_scale()))
	if content.size.x > 0 and content.size.y > 0 and Rect2i(Vector2i.ZERO, img.get_size()).encloses(content) \
			and content.size != img.get_size():
		img = img.get_region(content)
	var layer := CanvasLayer.new()
	layer.layer = 101  # encima del CRT: la imagen congelada ya lo trae
	add_child(layer)
	var rect := TextureRect.new()
	rect.texture = ImageTexture.create_from_image(img)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = DISSOLVE
	mat.set_shader_parameter("cell", maxf(2.0, roundf(xf.get_scale().x * 2.0)))
	rect.material = mat
	layer.add_child(rect)
	var tw := layer.create_tween()
	tw.tween_method(func(v: float): mat.set_shader_parameter("progress", v), 0.0, 1.0, Settings.t(0.42))
	tw.tween_callback(layer.queue_free)
	return true


func _bg_intensity(value: float) -> void:
	create_tween().tween_method(func(v: float): _bg_material.set_shader_parameter("intensity", v),
			_bg_material.get_shader_parameter("intensity"), value, 0.6)


# ---------------------------------------------------------------- título

func _show_title() -> void:
	_bg_intensity(1.4)
	Sfx.play_music("menu")
	var menu := _title_menu()
	if not Settings.title_classic:
		_logo_letters.clear()
		_set_screen(TitleScreen.new().setup(menu))
		return
	_show_title_classic(menu)


## Botones del menú principal (los usan las dos pantallas de inicio).
func _title_menu() -> VBoxContainer:
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 4)
	menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var saved := SaveGame.load_run()
	if not saved.is_empty():
		var cont := UI.button(Lang.t("Continuar (mesa %d)") % saved["run"].mesa, Pal.CHIPS)
		cont.custom_minimum_size = Vector2(170, 26)
		cont.pressed.connect(func(): _continue_run(saved))
		menu.add_child(cont)
	var play := UI.button("Nueva partida", Pal.ORANGE)
	play.custom_minimum_size = Vector2(170, 26)
	play.pressed.connect(_show_new_run)
	menu.add_child(play)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	menu.add_child(row)
	var logros := UI.button(Lang.t("Logros (%d/%d)") % [Profile.achievements.size(), Logros.DEFS.size()], Pal.GRAY_DARK)
	logros.pressed.connect(_show_achievements)
	logros.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(logros)
	var album := UI.button("Colección", Pal.GRAY_DARK)
	album.pressed.connect(_show_collection.bind(0))
	album.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(album)
	var options := UI.button("Opciones", Pal.GRAY_DARK)
	options.pressed.connect(_show_options)
	menu.add_child(options)
	var credits := UI.button("Créditos", Pal.GRAY_DARK)
	credits.pressed.connect(_show_credits)
	menu.add_child(credits)
	var quit := UI.button("Salir", Pal.GRAY_DARK)
	quit.pressed.connect(func(): get_tree().quit())
	menu.add_child(quit)
	if not Input.get_connected_joypads().is_empty():
		var pad := UI.label("Mando: stick mueve - A elige - X marca - Y juega - B vuelve", UI.SMALL,
				Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER)
		pad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		menu.add_child(pad)
	if Demo.ENABLED:
		var demo := UI.label("DEMO - el juego completo tiene 8 mesas", UI.SMALL, Pal.NEON_PINK,
				HORIZONTAL_ALIGNMENT_CENTER)
		demo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		menu.add_child(demo)
	return menu


## Pantalla de inicio anterior (Opciones > Inicio clásico).
func _show_title_classic(menu: VBoxContainer) -> void:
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
	# Logo letra por letra: ondula como una ola y un brillo lo recorre cada tanto (ver _process)
	_logo_letters.clear()
	_logo_time = 0.0
	for ch in "DOMINOOM":
		var letter := UI.label(ch, UI.BIG, Pal.GOLD_LIGHT)
		letter.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		letter.add_theme_color_override("font_outline_color", Pal.MULT_DARK)
		letter.add_theme_constant_override("outline_size", 4)
		letter.add_theme_color_override("font_shadow_color", Pal.INK)
		letter.add_theme_constant_override("shadow_offset_x", 2)
		letter.add_theme_constant_override("shadow_offset_y", 2)
		logo_holder.add_child(letter)
		letter.scale = Vector2(2, 2)
		_logo_letters.append(letter)
	v.add_child(UI.label("dominó, apuestas y humo - un roguelite de fichas", UI.SMALL, Pal.CHALK_DIM,
			HORIZONTAL_ALIGNMENT_CENTER))

	v.add_child(menu)

	var foot := UI.label("v%s" % ProjectSettings.get_setting("application/config/version", "0.3"), UI.SMALL, Color(Pal.CHALK, 0.3), HORIZONTAL_ALIGNMENT_RIGHT)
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


func _start_run(seed_text: String, juego: String = "clasico", apuesta: int = 1, seeded: bool = false) -> void:
	run = RunState.create(seed_text, juego, apuesta)
	run.seeded = seeded
	Sfx.play("shuffle")
	_show_round()


## Elegir juego inicial, apuesta y semilla antes de empezar.
func _show_new_run() -> void:
	var v := _new_overlay(0.75)
	_overlay.set_meta("closable", true)
	v.add_child(UI.label("NUEVA PARTIDA", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	var ids: Array = Juegos.ids()
	var state := {"i": maxi(ids.find(Profile.last_juego), 0), "apuesta": Profile.last_apuesta}
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	v.add_child(row)
	var prev := UI.button("<", Pal.GRAY_DARK)
	prev.custom_minimum_size = Vector2(22, 0)
	prev.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(prev)
	var card_holder := CenterContainer.new()
	card_holder.custom_minimum_size = Vector2(PixelArt.CARD_W * 2 + 4, PixelArt.CARD_H * 2 + 6)
	row.add_child(card_holder)
	var next := UI.button(">", Pal.GRAY_DARK)
	next.custom_minimum_size = Vector2(22, 0)
	next.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(next)
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(230, 0)
	info.add_theme_constant_override("separation", 3)
	row.add_child(info)
	var name_l := UI.label("", UI.SMALL, Pal.GOLD_LIGHT)
	info.add_child(name_l)
	var desc_l := UI.label("", UI.SMALL, Pal.CHALK)
	desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_l.custom_minimum_size = Vector2(230, 30)
	info.add_child(desc_l)
	info.add_child(HSeparator.new())
	var ap_row := HBoxContainer.new()
	ap_row.add_theme_constant_override("separation", 4)
	info.add_child(ap_row)
	var ap_prev := UI.button("<", Pal.GRAY_DARK)
	ap_row.add_child(ap_prev)
	var ap_name := UI.label("", UI.SMALL, Pal.CHALK)
	ap_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ap_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ap_row.add_child(ap_name)
	var ap_next := UI.button(">", Pal.GRAY_DARK)
	ap_row.add_child(ap_next)
	var ap_desc := UI.label("", UI.SMALL, Pal.CHALK_DIM)
	ap_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ap_desc.custom_minimum_size = Vector2(230, 0)
	info.add_child(ap_desc)
	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 4)
	seed_row.add_child(UI.label("Semilla", UI.SMALL, Pal.CHALK_DIM))
	var seed_input := LineEdit.new()
	seed_input.placeholder_text = "al azar"
	seed_input.custom_minimum_size = Vector2(110, 0)
	seed_input.max_length = 12
	seed_row.add_child(seed_input)
	info.add_child(seed_row)
	# La semilla solo aparece si se habilitó en Opciones; esas runs no dan logros ni desbloqueos
	seed_row.visible = Settings.seed_select
	if Settings.seed_select:
		var note := UI.label("Con semilla elegida no se ganan logros ni desbloqueos.", UI.SMALL, Pal.CHALK_DIM)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(200, 0)
		info.add_child(note)
	var buttons := _buttons_row(v)
	var go := UI.button("Jugar", Pal.ORANGE)
	buttons.add_child(go)
	var back := UI.button("Volver", Pal.GRAY_DARK)
	back.pressed.connect(_close_overlay)
	buttons.add_child(back)

	var refresh := func():
		var id: String = ids[state["i"]]
		var locked := not Profile.is_juego_unlocked(id)
		for c in card_holder.get_children():
			c.queue_free()
		var card := CardView.new().setup_juego(id, locked, 2)
		card_holder.add_child(card)
		name_l.text = Juegos.DEFS[id]["name"] if not locked else "Juego bloqueado"
		desc_l.text = Lang.t(Juegos.DEFS[id]["desc"]) if not locked else Lang.t("Para desbloquear: %s") % Lang.t(Juegos.DEFS[id]["unlock"])
		var top := Profile.max_apuesta(id)
		state["apuesta"] = clampi(state["apuesta"], 1, top)
		var a: int = state["apuesta"]
		ap_name.text = Lang.t("Apuesta %d: %s") % [a, Apuestas.display_name(a)]
		ap_name.add_theme_color_override("font_color", Color(Apuestas.DEFS[a - 1]["color"]).lightened(0.2))
		ap_desc.text = Lang.t(Apuestas.DEFS[a - 1]["desc"]) + (Lang.t(" (más todas las anteriores)") if a > 2 else "")
		if top < Apuestas.MAX and a == top:
			ap_desc.text += "\n" + Lang.t("Ganale con este juego para subir la apuesta.")
		ap_prev.disabled = a <= 1
		ap_next.disabled = a >= top
		go.disabled = locked
	var move := func(d: int):
		state["i"] = posmod(state["i"] + d, ids.size())
		Sfx.play("pick", 1.0 + d * 0.05)
		refresh.call()
	prev.pressed.connect(move.bind(-1))
	next.pressed.connect(move.bind(1))
	ap_prev.pressed.connect(func():
		state["apuesta"] -= 1
		refresh.call())
	ap_next.pressed.connect(func():
		state["apuesta"] += 1
		refresh.call())
	go.pressed.connect(func():
		var s := seed_input.text.strip_edges().to_upper() if Settings.seed_select else ""
		Profile.last_juego = ids[state["i"]]
		Profile.last_apuesta = state["apuesta"]
		Profile.save_profile()
		_start_run(s if s != "" else RunState.random_seed(), ids[state["i"]], state["apuesta"], s != ""))
	seed_input.text_submitted.connect(func(_t):
		if not go.disabled:
			go.pressed.emit())
	refresh.call()


func _continue_run(saved: Dictionary) -> void:
	run = saved["run"]
	if saved["phase"] == "shop":
		_show_shop()
	else:
		_show_round()


# ---------------------------------------------------------------- flujo

func _show_round() -> void:
	Profile.suspended = run.seeded
	_bg_intensity(1.0)
	Sfx.play_music("capo" if run.is_capo_round() else "bar")
	SaveGame.save(run, "round")
	var s := RoundScreen.new().setup(run)
	s.round_finished.connect(_on_round_finished)
	_set_screen(s)


func _on_round_finished(won: bool) -> void:
	if not won and run.try_revive():
		Profile.unlock("fenix")
		_revive_modal()
		return
	if not won:
		run.fail()
		SaveGame.clear()
		_show_end()
		return
	Profile.on_round_won(run, run.current_round)
	var defeated := run.rival_name()
	var was_capo := run.is_capo_round()
	var lines := run.cash_out()
	Profile.check_run(run)
	if Demo.ENABLED and not run.is_over and run.mesa > Demo.MESAS:
		SaveGame.clear()
		_cash_out_modal(Lang.t("¡Le ganaste a %s!") % defeated, lines, "Seguir", _show_demo_end)
		return
	if not run.is_victory:
		SaveGame.save(run, "shop")
	else:
		SaveGame.clear()
	var next_text := "Ver resultado" if run.is_victory else "Ir a la tienda"
	_cash_out_modal(Lang.t("¡Le ganaste a %s!") % defeated, lines, next_text, func():
		if run.is_victory:
			_show_end()
		elif was_capo:
			_pacto_modal()
		else:
			_show_shop())


## Después de vencer a un Capo: firmar un pacto (o ninguno).
func _pacto_modal() -> void:
	var offers := Pactos.offer(run, 2)
	if offers.is_empty():
		_show_shop()
		return
	Sfx.play("capo", 0.8)
	var v := _new_overlay(0.8)
	var t := UI.label("Un desconocido te ofrece un pacto", UI.BIG, Pal.MULT_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_outline_color", Pal.INK)
	t.add_theme_constant_override("outline_size", 4)
	v.add_child(t)
	v.add_child(UI.label("Dura toda la run. Pensalo bien.", UI.SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	for i in offers.size():
		var id: String = offers[i]
		var d: Dictionary = Pactos.DEFS[id]
		var col := VBoxContainer.new()
		col.custom_minimum_size = Vector2(150, 0)
		col.add_theme_constant_override("separation", 3)
		row.add_child(col)
		var holder := CenterContainer.new()
		col.add_child(holder)
		var card := CardView.new().setup_pacto(id, 2)
		holder.add_child(card)
		card.modulate.a = 0.0
		card.create_tween().tween_property(card, "modulate:a", 1.0, Settings.t(0.25)).set_delay(0.15 * i)
		col.add_child(UI.label(d["name"], UI.SMALL, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
		var good := UI.label(d["good"], UI.SMALL, Color("7ed37e"), HORIZONTAL_ALIGNMENT_CENTER)
		good.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(good)
		var bad := UI.label(d["bad"], UI.SMALL, Pal.MULT_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
		bad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(bad)
		var b := UI.button("Firmar", Pal.MULT)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func():
			Pactos.sign(id, run)
			Profile.check_run(run)
			Sfx.play("boom", 1.2, -4.0)
			Fx.burst(self, card.get_global_rect().get_center(), Pal.MULT, 30, 120)
			SaveGame.save(run, "shop")
			_show_shop())
		col.add_child(b)
	var buttons := _buttons_row(v)
	var skip := UI.button("No firmar nada", Pal.GRAY_DARK)
	skip.pressed.connect(_show_shop)
	buttons.add_child(skip)


## Fin de la demo: invitación a agregar el juego a la lista de deseados.
func _show_demo_end() -> void:
	Profile.on_run_end(run)
	_bg_intensity(1.4)
	var v := _new_overlay(0.8)
	var t := UI.label("¡Terminaste la demo!", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_outline_color", Pal.INK)
	t.add_theme_constant_override("outline_size", 4)
	v.add_child(t)
	v.add_child(HSeparator.new())
	for line in Demo.PITCH:
		v.add_child(UI.label(line, UI.SMALL, Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER))
	var buttons := _buttons_row(v)
	var wish := UI.button("Agregar a deseados", Pal.ORANGE)
	wish.pressed.connect(func(): OS.shell_open(Demo.STORE_URL))
	buttons.add_child(wish)
	var menu_btn := UI.button("Menú", Pal.GRAY_DARK)
	menu_btn.pressed.connect(_show_title)
	buttons.add_child(menu_btn)


func _show_shop() -> void:
	Profile.suspended = run.seeded
	_bg_intensity(0.7)
	Sfx.play_music("shop")
	var s := ShopScreen.new().setup(run)
	s.done.connect(_show_round)
	_set_screen(s)


func _show_end() -> void:
	Profile.on_run_end(run)
	var unlocked := Profile.take_new_unlocks()
	_bg_intensity(1.6 if run.is_victory else 0.5)
	var title := "¡GANASTE LA RUN!" if run.is_victory else Lang.t("Perdiste en la mesa %d") % run.mesa
	if run.endless:
		title = Lang.t("Infinito: llegaste a la mesa %d") % run.mesa
	var rows: Array = [
		["Rival", "Todos" if run.is_victory else run.rival_name()],
		["Rondas ganadas", str(run.rounds_won)],
		["Mejor jugada", UI.format_number(run.best_play)],
		["Amuletos", str(run.amuletos.size())],
		["Fichas en la colección", str(run.collection.size())],
		["Juego inicial", Juegos.DEFS[run.juego]["name"]],
		["Apuesta", Apuestas.display_name(run.apuesta)],
		["Semilla", run.seed_text],
	]
	for id in unlocked:
		rows.append(["¡Nuevo juego desbloqueado!", Juegos.DEFS[id]["name"]])
	if run.is_victory and run.apuesta < Apuestas.MAX:
		rows.append(["¡Nueva apuesta!", Apuestas.display_name(run.apuesta + 1)])
	var seed_text := run.seed_text
	var juego := run.juego
	var apuesta := run.apuesta
	_modal(title, rows, "Nueva partida", _show_new_run,
			"Repetir semilla" if Settings.seed_select else "", func(): _start_run(seed_text, juego, apuesta, true),
			Pal.GOLD_LIGHT if run.is_victory else Pal.MULT_LIGHT)
	var menu_btn := UI.button("Menú", Pal.GRAY_DARK)
	menu_btn.pressed.connect(_show_title)
	_overlay.find_child("Buttons", true, false).add_child(menu_btn)
	if run.is_victory and not Demo.ENABLED:
		# Modo infinito: la misma run sigue en la mesa 9 con objetivos que se disparan
		var endless_btn := UI.button("Modo infinito", Pal.NEON_PINK.darkened(0.2))
		endless_btn.tooltip_text = "Seguí con esta run: cada mesa pide casi el doble que la anterior."
		endless_btn.pressed.connect(func():
			run.continue_endless()
			SaveGame.save(run, "shop")
			Sfx.play("capo")
			_show_shop())
		_overlay.find_child("Buttons", true, false).add_child(endless_btn)
	if run.is_victory:
		for i in 6:
			get_tree().create_timer(i * 0.3).timeout.connect(func():
				Fx.burst(self, Vector2(randf_range(100, 540), randf_range(60, 200)),
						[Pal.GOLD, Pal.NEON_PINK, Pal.CHIPS_LIGHT].pick_random(), 30, 150)
				Sfx.play("money", 1.0 + i * 0.1))


# ---------------------------------------------------------------- ventanas

func _new_overlay(dim: float = 0.6) -> VBoxContainer:
	Tips.close(get_tree())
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


## La Fénix se quema y te devuelve a la misma ronda.
func _revive_modal() -> void:
	Sfx.play("boom", 0.8)
	Fx.shake(4.0, 0.3)
	var v := _new_overlay()
	var t := UI.label("¡La Fénix renace!", UI.BIG, Pal.ORANGE, HORIZONTAL_ALIGNMENT_CENTER)
	t.add_theme_color_override("font_outline_color", Pal.INK)
	t.add_theme_constant_override("outline_size", 4)
	v.add_child(t)
	var icon := TextureRect.new()
	icon.texture = ImageTexture.create_from_image(Icons.get_icon("fenix"))
	icon.custom_minimum_size = Vector2(48, 48)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	v.add_child(icon)
	v.add_child(UI.label(Lang.t("Se quemó en el intento: volvés a jugar contra %s.") % run.rival_name(), UI.SMALL,
			Pal.CHALK, HORIZONTAL_ALIGNMENT_CENTER))
	var buttons := _buttons_row(v)
	var b := UI.button("Revancha", Pal.ORANGE)
	b.pressed.connect(func():
		_close_overlay()
		_show_round())
	buttons.add_child(b)


## Créditos y licencias (incluye el aviso MIT de Godot, que es obligatorio).
func _show_credits() -> void:
	var v := _new_overlay(0.85)
	_overlay.set_meta("closable", true)
	v.add_child(UI.label("CRÉDITOS", UI.BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	for line in [
			["Diseño, programación, arte y sonido", "Scarce12"],
			["Fuente Monogram", "datagoblin (CC0)"],
			["Motor", "Godot Engine (MIT)"],
	]:
		var h := HBoxContainer.new()
		var l := UI.label(line[0], UI.SMALL, Pal.CHALK_DIM)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var r := UI.label(line[1], UI.SMALL, Pal.CHALK)
		r.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		h.add_child(r)
		v.add_child(h)
	v.add_child(UI.label("Licencia de Godot Engine:", UI.SMALL, Pal.GOLD_LIGHT))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(360, 120)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var text := Engine.get_license_text().replace("\n\n", "\u00a7").replace("\n", " ").replace("\u00a7", "\n\n")
	var lic := UI.label(text, UI.SMALL, Pal.CHALK_DIM)
	lic.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	lic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lic.custom_minimum_size = Vector2(350, 0)
	scroll.add_child(lic)
	var buttons := _buttons_row(v)
	var back := UI.button("Volver", Pal.GRAY_DARK)
	back.pressed.connect(_close_overlay)
	buttons.add_child(back)


## Lista de logros (los que faltan se ven apagados).
func _show_achievements() -> void:
	var v := _new_overlay(0.8)
	_overlay.set_meta("closable", true)
	v.add_child(UI.label(Lang.t("LOGROS  %d/%d") % [Profile.achievements.size(), Logros.DEFS.size()], UI.BIG,
			Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(HSeparator.new())
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 236)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 1)
	scroll.add_child(grid)
	for id in Logros.DEFS:
		var got := Profile.has_achievement(id)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		h.custom_minimum_size = Vector2(180, 0)
		var icon := TextureRect.new()
		icon.texture = PixelArt.mini_trophy(got)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		h.add_child(icon)
		var l := UI.label(Logros.DEFS[id]["name"], UI.SMALL, Pal.GOLD_LIGHT if got else Pal.GRAY)
		l.tooltip_text = Lang.t(Logros.DEFS[id]["desc"])
		var am_id := Logros.amuleto_of(id)
		if am_id != "":
			l.tooltip_text += "\n" + Lang.t("Desbloquea el amuleto: %s") % Lang.t(Catalog.create_amuleto(am_id).display_name)
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		h.add_child(l)
		grid.add_child(h)
	v.add_child(UI.label("Pasá el mouse por un logro para ver cómo se consigue.", UI.SMALL, Pal.CHALK_DIM,
			HORIZONTAL_ALIGNMENT_CENTER))
	var buttons := _buttons_row(v)
	var back := UI.button("Volver", Pal.GRAY_DARK)
	back.pressed.connect(_show_title)
	buttons.add_child(back)


## Colección: todo el contenido del juego. Los amuletos bloqueados se ven en sombra y dicen cómo se consiguen.
func _show_collection(tab: int = 0) -> void:
	var v := _new_overlay(0.8)
	_overlay.set_meta("closable", true)
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 6)
	v.add_child(tabs)
	var names := ["Amuletos", "Estampitas", "Capos"]
	for i in names.size():
		var b := UI.button(names[i], Pal.ORANGE if i == tab else Pal.GRAY_DARK)
		b.pressed.connect(_show_collection.bind(i))
		tabs.add_child(b)
	v.add_child(HSeparator.new())
	var ids: Array = []
	match tab:
		0:
			ids = Catalog.amuleto_ids()
			ids.sort_custom(func(x, y): return Catalog.amuleto_rarity(x) < Catalog.amuleto_rarity(y))
		1:
			ids = Estampitas.ids()
		2:
			ids = Catalog.capo_ids()
	var grid := GridContainer.new()
	grid.columns = 16 if tab == 0 else 11
	grid.add_theme_constant_override("h_separation", 6 if tab == 0 else 12)
	grid.add_theme_constant_override("v_separation", 4)
	var center := CenterContainer.new()
	center.custom_minimum_size = Vector2(580, 0)
	center.add_child(grid)
	v.add_child(center)
	var unlocked := 0
	for id in ids:
		var icon := TextureRect.new()
		icon.texture = PixelArt.icon(id)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(24, 24) if tab == 0 else Vector2(36, 36)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		var tip := ""
		match tab:
			0:
				var am := Catalog.create_amuleto(id)
				var lock := Logros.lock_of(id)
				if lock != "" and not Profile.has_achievement(lock):
					icon.modulate = Color(0.05, 0.05, 0.08, 0.9)
					tip = "%s\n%s" % [Lang.t("Bloqueado"), Lang.t("Se desbloquea con el logro «%s»: %s") % [
							Lang.t(Logros.DEFS[lock]["name"]), Lang.t(Logros.DEFS[lock]["desc"])]]
				else:
					unlocked += 1
					tip = "%s  (%s, $%d)\n%s" % [Lang.t(am.display_name), Lang.t(Pal.RARITY_NAMES[am.rarity]),
							am.price, Lang.t(am.description)]
			1:
				unlocked += 1
				tip = "%s  ($%d)\n%s" % [Lang.t(Estampitas.display_name(id)), Estampitas.price(id),
						Lang.t(Estampitas.description(id))]
			2:
				var capo := Catalog.create_capo(id)
				var beaten: bool = Profile.capos_beaten.has(id)
				unlocked += int(beaten)
				if not beaten:
					icon.modulate = Color(0.55, 0.55, 0.6)
				tip = "%s%s\n%s" % [Lang.t(capo.display_name), "  ✓" if beaten else "", Lang.t(capo.description)]
		icon.tooltip_text = tip
		grid.add_child(icon)
	var foot := ""
	match tab:
		0:
			foot = Lang.t("%d de %d amuletos desbloqueados. Los demás se ganan con logros.") % [unlocked, ids.size()]
		1:
			foot = Lang.t("%d estampitas. Se usan durante la ronda sobre las fichas marcadas.") % ids.size()
		2:
			foot = Lang.t("Le ganaste a %d de %d Capos.") % [unlocked, ids.size()]
	v.add_child(UI.label(foot, UI.SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UI.label("Pasá el mouse por un ícono para ver qué hace.", UI.SMALL, Pal.CHALK_DIM,
			HORIZONTAL_ALIGNMENT_CENTER))
	var buttons := _buttons_row(v)
	var back := UI.button("Volver", Pal.GRAY_DARK)
	back.pressed.connect(_show_title)
	buttons.add_child(back)


## Cartelito de logro que entra por arriba a la derecha.
func _toast_achievement(id: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.panel_style(Pal.CHARCOAL, Pal.GOLD, 2, 4))
	layer.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	var icon := TextureRect.new()
	icon.texture = PixelArt.icon("logro")
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	h.add_child(icon)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -4)
	h.add_child(col)
	col.add_child(UI.label("¡Logro!", UI.SMALL, Pal.CHALK_DIM))
	col.add_child(UI.label(Logros.DEFS[id]["name"], UI.SMALL, Pal.GOLD_LIGHT))
	var am_id := Logros.amuleto_of(id)
	if am_id != "":
		col.add_child(UI.label(Lang.t("Nuevo amuleto: %s") % Lang.t(Catalog.create_amuleto(am_id).display_name),
				UI.SMALL, Pal.CHIPS_LIGHT))
	p.reset_size()
	p.position = Vector2(get_viewport().get_visible_rect().size.x - p.size.x - 6, -p.size.y - 4)
	Sfx.play("win", 1.4, -6.0)
	var tw := p.create_tween()
	tw.tween_property(p, "position:y", 6.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.8)
	tw.tween_property(p, "position:y", -p.size.y - 4, 0.3)
	tw.tween_callback(layer.queue_free)


func _close_overlay() -> void:
	Sfx.music_muffled(false)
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


## Si la ventana pierde el foco (Alt+Tab, botón de Steam en la Deck) en plena ronda o tienda,
## se abre la pausa sola para que nada siga pasando sin que lo veas.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Botón/gesto Atrás de Android: hace lo mismo que Esc; en el menú principal sale del juego
		if _overlay == null and not (_screen is RoundScreen or _screen is ShopScreen):
			get_tree().quit()
			return
		for pressed in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.pressed = pressed
			Input.parse_input_event(ev)
		return
	# (Profile.read_only = lo está manejando una herramienta automática: no se pausa)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _overlay == null and not Profile.read_only \
			and (_screen is RoundScreen or _screen is ShopScreen):
		_show_pause()


func _show_pause() -> void:
	var v := _new_overlay(0.7)
	_overlay.set_meta("closable", true)
	Sfx.music_muffled(true)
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
	# Interruptores en dos columnas para que entre todo en la pantalla
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 2)
	v.add_child(grid)
	_toggle(grid, "Filtro CRT", Settings.crt, func(x): Settings.crt = x)
	_toggle(grid, "Temblor de pantalla", Settings.screen_shake, func(x): Settings.screen_shake = x)
	_toggle(grid, "Pantalla completa", Settings.fullscreen, func(x): Settings.fullscreen = x)
	_toggle(grid, "Píxeles exactos", Settings.pixel_perfect, func(x): Settings.pixel_perfect = x)
	_toggle(grid, "Elegir semilla", Settings.seed_select, func(x): Settings.seed_select = x)
	_toggle(grid, "Tienda clásica", Settings.shop_classic, func(x): Settings.shop_classic = x)
	_toggle(grid, "Cartas clásicas", Settings.cards_classic, func(x): Settings.cards_classic = x)
	_toggle(grid, "Inicio clásico", Settings.title_classic, func(x): Settings.title_classic = x)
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
	var lang_row := HBoxContainer.new()
	var ll := UI.label("Idioma", UI.SMALL, Pal.CHALK)
	ll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang_row.add_child(ll)
	var choices: Array = ["auto"] + Lang.LOCALES
	var lang_name := func(c: String) -> String:
		return Lang.t("Automático") if c == "auto" else Lang.LOCALE_NAMES[c]
	var lang := UI.button(lang_name.call(Settings.language), Pal.GRAY_DARK)
	lang.custom_minimum_size = Vector2(120, 0)
	lang.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	lang.pressed.connect(func():
		Settings.language = choices[(choices.find(Settings.language) + 1) % choices.size()]
		Settings.apply()
		Settings.save_settings()
		_show_options())
	lang_row.add_child(lang)
	v.add_child(lang_row)
	var buttons := _buttons_row(v)
	var tips := UI.button("Ver consejos otra vez", Pal.GRAY_DARK)
	tips.pressed.connect(func():
		Profile.reset_help()
		Profile.save_profile()
		tips.disabled = true
		tips.text = Lang.t("Los consejos van a volver a aparecer."))
	buttons.add_child(tips)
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


func _toggle(v: Container, text: String, value: bool, setter: Callable) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(165, 0)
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
