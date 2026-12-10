extends SceneTree
## Arte para la tienda de Steam y el ícono del juego, hecho con el mismo pixel art del juego.
## Cada imagen se compone a baja resolución y se agranda x2/x3/x4/x8 sin suavizar (píxeles nítidos).
## Uso: Godot_console.exe --path . --script res://tools/store_art.gd -- [carpeta]   (por defecto store/)

const BG_SHADER := preload("res://assets/shaders/background.gdshader")

## nombre: [ancho base, alto base, escala, opciones]
const LAYOUTS := {
	"header_capsule": [460, 215, 2, {"logo": 2, "logo_x": 0.3, "cards": "right", "tiles": 14}],
	"small_capsule": [231, 87, 2, {"logo": 1, "logo_x": 0.5, "tiles": 8}],
	"main_capsule": [616, 353, 2, {"logo": 3, "logo_x": 0.5, "logo_y": 0.3, "cards": "bottom", "tiles": 22, "tag": true}],
	"vertical_capsule": [187, 224, 4, {"logo": 1, "logo_x": 0.5, "logo_y": 0.16, "cards": "bottom", "tiles": 10}],
	"library_capsule": [200, 300, 3, {"logo": 1, "logo_x": 0.5, "logo_y": 0.14, "cards": "bottom", "tiles": 12, "tag": true}],
	"library_hero": [480, 155, 8, {"cards": "sides", "tiles": 18}],
	"library_logo": [320, 180, 4, {"logo": 2, "logo_x": 0.5, "logo_y": 0.5, "transparent": true}],
	"page_background": [719, 405, 2, {"tiles": 26, "dim": true}],
	"community_icon": [46, 46, 4, {"icon": true}],
	"icon": [32, 32, 8, {"icon": true, "transparent": true}],
}

var _font: Font


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else ProjectSettings.globalize_path("res://store")
	DirAccess.make_dir_recursive_absolute(out)
	_font = load("res://assets/fonts/monogram-extended.ttf")
	for name in LAYOUTS:
		var l: Array = LAYOUTS[name]
		var img := await _render(l[0], l[1], l[3])
		img.resize(l[0] * l[2], l[1] * l[2], Image.INTERPOLATE_NEAREST)
		var path := "%s/%s.png" % [out, name]
		img.save_png(path)
		print("arte: ", path, " ", img.get_size())
	quit()


func _render(w: int, h: int, opt: Dictionary) -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(w, h)
	vp.transparent_bg = opt.get("transparent", false)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(vp)
	var stage := Control.new()
	stage.size = Vector2(w, h)
	vp.add_child(stage)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(str(w) + "x" + str(h))

	if not opt.get("transparent", false):
		var bg := ColorRect.new()
		bg.size = Vector2(w, h)
		var m := ShaderMaterial.new()
		m.shader = BG_SHADER
		m.set_shader_parameter("intensity", 0.8 if opt.get("dim", false) else 1.3)
		bg.material = m
		stage.add_child(bg)

	if opt.get("icon", false):
		_icon(stage, w, h, opt.get("transparent", false))
	else:
		for i in int(opt.get("tiles", 0)):
			_tile(stage, rng, Vector2(rng.randf_range(-10, w - 10), rng.randf_range(-20, h - 20)),
					rng.randf_range(0.25, 0.55) if opt.get("dim", false) else rng.randf_range(0.35, 0.95))
		match opt.get("cards", ""):
			"right":
				_fan(stage, Vector2(w * 0.8, h * 0.55), 2, rng)
			"bottom":
				_fan(stage, Vector2(w * 0.5, h * 0.62), 2 if w >= 180 else 1, rng)
			"sides":
				_fan(stage, Vector2(w * 0.14, h * 0.55), 1, rng)
				_fan(stage, Vector2(w * 0.86, h * 0.55), 1, rng)
		if opt.has("logo"):
			_logo(stage, Vector2(w * float(opt.get("logo_x", 0.5)), h * float(opt.get("logo_y", 0.42))), int(opt["logo"]),
					opt.get("tag", false))

	for i in 4:
		await process_frame
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return img


func _tile(parent: Control, rng: RandomNumberGenerator, pos: Vector2, alpha: float) -> void:
	var a := rng.randi_range(0, 6)
	var b := rng.randi_range(0, 6)
	var tex := PixelArt.tile(a, b, [0, 0, 0, 1, 2, 3, 4].pick_random(), false)
	var t := TextureRect.new()
	t.texture = tex
	t.position = pos.round()
	t.pivot_offset = tex.get_size() / 2.0
	t.rotation = rng.randf_range(-0.7, 0.7)
	t.modulate = Color(1, 1, 1, alpha)
	parent.add_child(t)


## Abanico de amuletos (los legendarios y raros más vistosos).
func _fan(parent: Control, center: Vector2, scale: int, rng: RandomNumberGenerator) -> void:
	var cards := [["racha_caliente", 2], ["domino_de_oro", 3], ["gato_negro", 2]]
	for i in cards.size():
		var tex := PixelArt.amuleto_card(cards[i][0], cards[i][1])
		var t := TextureRect.new()
		t.texture = tex
		t.scale = Vector2(scale, scale)
		t.pivot_offset = tex.get_size() / 2.0
		t.position = (center - tex.get_size() / 2.0 + Vector2((i - 1) * 26 * scale, absf(i - 1) * 5 * scale)).round()
		t.rotation = (i - 1) * 0.22 + rng.randf_range(-0.03, 0.03)
		parent.add_child(t)


func _logo(parent: Control, center: Vector2, scale: int, tag: bool) -> void:
	var holder := Control.new()
	parent.add_child(holder)
	var l := Label.new()
	l.text = "DOMINOOM"
	l.add_theme_font_override("font", _font)
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_color_override("font_color", Pal.GOLD_LIGHT)
	l.add_theme_color_override("font_outline_color", Pal.MULT_DARK)
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_color_override("font_shadow_color", Pal.INK)
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	holder.add_child(l)
	l.reset_size()
	l.scale = Vector2(scale, scale)
	l.position = (center - l.size * scale / 2.0).round()
	if tag:
		var s := Label.new()
		s.text = "un roguelite de dominó"
		s.add_theme_font_override("font", _font)
		s.add_theme_font_size_override("font_size", 16)
		s.add_theme_color_override("font_color", Pal.CHALK)
		s.add_theme_color_override("font_outline_color", Pal.INK)
		s.add_theme_constant_override("outline_size", 3)
		holder.add_child(s)
		s.reset_size()
		s.position = (center + Vector2(-s.size.x / 2.0, l.size.y * scale / 2.0 - 2)).round()


## Ícono: una ficha [6|6] dorada sobre una ficha de paño redonda.
func _icon(parent: Control, w: int, h: int, transparent: bool) -> void:
	if transparent:
		var disc := TextureRect.new()
		var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		var c := Vector2(w, h) / 2.0 - Vector2(0.5, 0.5)
		for y in h:
			for x in w:
				var d := Vector2(x, y).distance_to(c)
				if d <= w / 2.0 - 0.5:
					img.set_pixel(x, y, Pal.INK if d > w / 2.0 - 2.0 else Pal.FELT.lerp(Pal.FELT_DARK, d / (w / 2.0)))
		disc.texture = ImageTexture.create_from_image(img)
		parent.add_child(disc)
	# ficha [6|6] dibujada a mano, centrada (los íconos chicos no aguantan escalados ni rotaciones)
	var img2 := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var tw := 14 * w / 32
	var th := 26 * h / 32
	var x0 := (w - tw) / 2
	var y0 := (h - th) / 2
	img2.fill_rect(Rect2i(x0 + 2, y0 + 2, tw, th), Color(Pal.INK, 0.6))
	img2.fill_rect(Rect2i(x0, y0, tw, th), Pal.INK)
	img2.fill_rect(Rect2i(x0 + 1, y0 + 1, tw - 2, th - 2), Pal.IVORY)
	img2.fill_rect(Rect2i(x0 + 1, y0 + th - 3, tw - 2, 2), Pal.IVORY_SHADE)
	img2.fill_rect(Rect2i(x0 + 1, y0 + 1, 1, th - 2), Pal.WHITE)
	img2.fill_rect(Rect2i(x0 + 2, y0 + th / 2 - 1, tw - 4, 1), Pal.IVORY_SHADE.darkened(0.2))
	var pip := Pal.PIP_COLORS[6]
	var ps := maxi(2, w / 16)
	for half in 2:
		var top := y0 + 3 + half * (th / 2)
		for row in 3:
			for col in 2:
				var px := x0 + 3 + col * (tw - 6 - ps)
				var py := top + row * ((th / 2 - 6) / 2)
				img2.fill_rect(Rect2i(px, py, ps, ps), pip)
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img2)
	parent.add_child(t)
