extends Node
## Saca las capturas y graba el tráiler para la tienda, jugando solo con jugadas reales del juego.
## Lo arranca tools/media_tienda.gd cuando el juego ya está cargado.

const TXT := {
	"es": ["ENCADENA TUS FICHAS", "COMBINA 110 AMULETOS", "34 CAPOS. TODOS HACEN TRAMPA.", "Y SE LA TOMAN A PECHO."],
	"en": ["CHAIN YOUR TILES", "COMBINE 110 AMULETS", "34 CAPOS. THEY ALL CHEAT.", "AND THEY TAKE IT PERSONALLY."],
}

var main: Control
var root: Window
var out := ""
var lang := "es"
var trailer := false
var _n := 0


func _ready() -> void:
	root = get_tree().root
	_go.call_deferred()


func _go() -> void:
	var a := OS.get_cmdline_user_args()
	trailer = a[0] == "trailer"
	lang = a[1]
	out = a[2]
	seed(7)
	var settings = root.get_node("Settings")
	settings.language = "es_neutro" if lang == "es" else lang  # la tienda va en español neutro
	settings.fullscreen = false
	settings.game_speed = 1.5 if trailer else 1.0
	settings.apply()
	var profile = root.get_node("Profile")
	profile.read_only = true
	profile.stats["plays"] = 999
	profile.stats["rounds_won"] = 99
	profile.stats["runs"] = 99
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	await get_tree().process_frame
	if trailer:
		await _trailer()
	else:
		await _capturas()
	get_tree().quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	await get_tree().process_frame
	_n += 1
	var path := "%s/%02d_%s_%s.png" % [out, _n, name, lang]
	root.get_texture().get_image().save_png(path)
	print("captura: ", path)


func _t(a: int, b: int, e: int = 0) -> Tile:
	var t := Tile.new(a, b)
	t.enhancement = e as Tile.Enhancement
	return t


## Arma una ronda con amuletos, estampitas, mano y (si va) un Capo elegidos.
func _ronda(mesa: int, capo: String, amuletos: Array, mano: Array, target: int) -> RoundScreen:
	main.run = RunState.create("MEDIA%d" % mesa, "clasico", 1)
	main.run.seeded = true  # sin logros ni récords
	main.run.mesa = mesa
	main.run.money = 23
	for id in amuletos:
		main.run.amuletos.append(Catalog.create_amuleto(id))
	main.run.consumables.assign(["oro", "fuego"])
	for j in [Scoring.Jugada.ESCALERA, Scoring.Jugada.DOBLE_DOBLE, Scoring.Jugada.CAPICUA_REAL]:
		main.run.levels[j] = 3
	if capo != "":
		main.run.rival = RunState.CAPO_INDEX
		main.run.capo_ids[mesa - 1] = capo
	main._show_round()
	var s: RoundScreen = main._screen
	if not mano.is_empty():
		s.rs.hand.assign(mano)
		s.rs.capo_turn()  # que el Capo actúe sobre esta mano, no sobre la anterior
	s.rs.target = target
	s._refresh()
	return s


## La jugada de más puntos, con al menos `n` fichas.
func _mejor(rs: RoundState, n: int) -> Array[Placement]:
	var best: Array[Placement] = []
	var top := -1
	for m in rs.legal_moves():
		var typed: Array[Placement] = []
		typed.assign(m)
		var r: PlayResult = rs.preview(typed)
		if r.valid and typed.size() >= n and r.total > top:
			top = r.total
			best = typed
	return best


## Elige las fichas de a una, como una persona, y (si `jugar`) las juega.
func _jugar(s: RoundScreen, n: int, jugar := true) -> void:
	for p in _mejor(s.rs, n):
		s._stage(p.tile, p.side)
		await _wait(0.33)
	await _wait(0.35)
	if jugar:
		await s._play()


func _mano_linda() -> Array:
	return [_t(6, 6, 1), _t(6, 3, 3), _t(3, 3), _t(5, 6, 2), _t(1, 4), _t(5, 5, 3), _t(2, 6)]


func _tienda(plata: int) -> Node:
	main.run.money = plata
	main._show_shop()
	return main._screen


func _rant(s: RoundScreen) -> void:
	s.talk.say(CapoFrases.lines("la_heladera", "gana")[0])


# ---------------------------------------------------------------- capturas

func _capturas() -> void:
	var s := _ronda(3, "", ["racha_caliente", "domino_de_oro", "eco", "gato_negro"], _mano_linda(), 1800)
	await _wait(1.2)
	await _jugar(s, 3, false)
	await _shot("ronda")
	s.rs.target = 400
	s._refresh()
	s._play()
	var limit := 12.0
	while limit > 0.0 and not _hay_boom(s):
		await get_tree().process_frame
		limit -= 0.016
	await _wait(0.22)
	await _shot("boom")
	await _wait(3.0)

	s = _ronda(2, "el_escribano", ["el_contador", "farol", "bandoneon"], _mano_linda(), 1400)
	await _wait(5.5)
	s.talk.say(CapoFrases.lines("el_escribano", "habilidad")[0])
	await _wait(2.2)
	await _shot("capo_escribano")

	var shop := _tienda(31)
	await _wait(0.8)
	await _shot("tienda")
	shop._open_pack("fichas", shop.shop.open_sobre("fichas"))
	await _wait(1.6)
	await _shot("sobre")

	s = _ronda(4, "la_heladera", ["racha_caliente", "termo", "el_sifon", "la_banca"], _mano_linda(), 12000)
	await _wait(4.0)
	await _jugar(s, 3)
	await _wait(0.5)
	_rant(s)
	await _wait(6.5)
	await _shot("capo_enojado")

	main._pacto_modal()
	await _wait(1.2)
	await _shot("pacto")
	main._close_overlay()


func _hay_boom(s: RoundScreen) -> bool:
	for c in s.fx_layer.get_children():
		if c is Label and c.text == "¡BOOM!":
			return true
	return false


# ---------------------------------------------------------------- tráiler

## Cartel entre escenas: paño verde y una frase.
func _cartel(i: int, dur := 1.25) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 95
	root.add_child(layer)
	var bg := ColorRect.new()
	bg.color = Pal.FELT_DARK.darkened(0.45)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var l := UI.label(TXT[lang][i], 48, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", UI.font())
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.offset_left = 40
	l.offset_right = -40
	layer.add_child(l)
	l.pivot_offset = Vector2(320, 180)
	l.scale = Vector2(1.25, 1.25)
	l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	root.get_node("Sfx").play("total", 0.8, -3.0)
	await _wait(dur)
	layer.queue_free()


## Godot graba el AVI con los 256 niveles de brillo y el conversor de Windows lo lee como video "de TV"
## (16 a 235): sin esto, los tonos oscuros quedan negros en el MP4.
func _rango_de_video() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 128
	root.add_child(layer)
	var r := ColorRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D pantalla : hint_screen_texture, filter_nearest;
void fragment() { COLOR = vec4(texture(pantalla, SCREEN_UV).rgb * (219.0 / 255.0) + 16.0 / 255.0, 1.0); }"""
	r.material = ShaderMaterial.new()
	r.material.shader = sh
	layer.add_child(r)


func _trailer() -> void:
	_rango_de_video()
	await _wait(3.4)  # el logo se arma ficha por ficha

	await _cartel(0)
	var s := _ronda(3, "", ["racha_caliente", "domino_de_oro", "eco", "gato_negro"], _mano_linda(), 900)
	await _wait(0.7)
	await _jugar(s, 3)
	await _wait(0.2)

	await _cartel(1)
	main.run.amuletos.clear()
	main.run.amuletos.append(Catalog.create_amuleto("racha_caliente"))
	var shop = _tienda(60)
	await _wait(0.9)
	var bought := 0
	for i in shop.shop.offers.size():
		if bought < 2 and shop.shop.offers[i]["kind"] in ["amuleto", "estampita"] and shop.shop.why_not(i) == "":
			shop._on_buy(i)
			bought += 1
			await _wait(0.8)
	shop._open_pack("fichas", shop.shop.open_sobre("fichas"))
	await _wait(2.0)

	await _cartel(2)
	s = _ronda(2, "el_escribano", ["el_contador", "farol", "bandoneon"], _mano_linda(), 1400)
	await _wait(4.2)
	s = _ronda(3, "el_carterista", ["el_contador", "farol", "bandoneon"], _mano_linda(), 1400)
	await _wait(4.2)

	s = _ronda(4, "la_heladera", ["racha_caliente", "termo", "el_sifon", "la_banca", "domino_de_oro"], _mano_linda(), 999999)
	await _wait(3.0)
	await _jugar(s, 3)
	s.busy = true
	await _cartel(3)
	_rant(s)
	var limit := 6.5
	while s.talk.is_talking() and limit > 0.0:
		await get_tree().process_frame
		limit -= 1.0 / 30.0
	await _wait(0.3)

	# Cierre: el logo otra vez
	main._show_title()
	main._screen._next_talk = 99.0
	await _wait(4.0)
	print("trailer listo")
