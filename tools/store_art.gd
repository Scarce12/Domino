extends SceneTree
## Arte para la tienda de Steam y el ícono del juego, hecho con el mismo pixel art del juego.
## Cada imagen se compone a baja resolución y se agranda x2/x3/x4/x8 sin suavizar (píxeles nítidos).
## Uso: Godot_console.exe --path . --script res://tools/store_art.gd -- [carpeta]   (por defecto store/)

const BG_SHADER := preload("res://assets/shaders/background.gdshader")

## nombre: [ancho base, alto base, escala, opciones]. Los tamaños finales son los que pide Steam.
## Reglas de Steam: en las cápsulas solo puede ir el nombre del juego; en la biblioteca, el "hero" va
## sin ningún texto. "rows" = en cuántos renglones va el logo, "k" = tamaño de sus fichas.
const LAYOUTS := {
	"header_capsule": [460, 215, 2, {"rows": 1, "k": 3, "logo_y": 0.27, "cast": 0.76, "cast_scale": 3, "cast_n": 5, "tiles": 14}],
	"library_header": [460, 215, 2, {"rows": 1, "k": 3, "logo_y": 0.27, "cast": 0.76, "cast_scale": 3, "cast_n": 5, "tiles": 14}],
	"small_capsule": [231, 87, 2, {"rows": 1, "k": 2, "logo_y": 0.5, "tiles": 7}],
	"main_capsule": [616, 353, 2, {"rows": 1, "k": 4, "logo_y": 0.27, "cast": 0.73, "cast_scale": 4, "cast_n": 5, "tiles": 22}],
	"vertical_capsule": [187, 224, 4, {"rows": 2, "k": 3, "logo_y": 0.31, "cast": 0.79, "cast_scale": 2, "cast_n": 3, "tiles": 10}],
	"library_capsule": [200, 300, 3, {"rows": 2, "k": 3, "logo_y": 0.25, "cast": 0.73, "cast_scale": 3, "cast_n": 3, "tiles": 12}],
	"library_hero": [480, 155, 8, {"sides": true, "tiles": 18}],
	"library_logo": [320, 180, 4, {"rows": 2, "k": 5, "logo_y": 0.5, "transparent": true}],
	"page_background": [719, 405, 2, {"tiles": 26, "dim": true}],
	"community_icon": [46, 46, 4, {"icon": true, "jpg": true}],
	"icon": [32, 32, 8, {"icon": true, "transparent": true}],
}

## Reparto: se intercalan cartas y Capos para que se vean las dos cosas.
const CAST := ["am:domino_de_oro:3", "capo:la_heladera", "am:racha_caliente:2", "capo:el_ilusionista", "am:gato_negro:2"]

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
		var path := "%s/%s.%s" % [out, name, "jpg" if l[3].get("jpg", false) else "png"]
		if l[3].get("jpg", false):
			img.save_jpg(path, 1.0)
		else:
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
		if opt.has("cast"):
			_cast(stage, Vector2(w * 0.5, h * float(opt["cast"])), int(opt["cast_scale"]), int(opt["cast_n"]))
		if opt.get("sides", false):
			_cast(stage, Vector2(w * 0.13, h * 0.5), 2, 2, 0)
			_cast(stage, Vector2(w * 0.87, h * 0.5), 2, 2, 2)
		if opt.has("rows"):
			_logo(stage, Vector2(w * 0.5, h * float(opt["logo_y"])), int(opt["rows"]), int(opt["k"]))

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


## Fila de cartas y retratos de Capos, en abanico suave.
func _cast(parent: Control, center: Vector2, scale: int, count: int, from: int = -1) -> void:
	var first: int = from if from >= 0 else (CAST.size() - count) / 2
	for i in count:
		var parts: PackedStringArray = CAST[first + i].split(":")
		var tex: Texture2D
		if parts[0] == "am":
			tex = PixelArt.amuleto_card(parts[1], int(parts[2]))
		else:
			tex = _portrait(parts[1])
		var off := i - (count - 1) / 2.0
		var t := TextureRect.new()
		t.texture = tex
		t.scale = Vector2(scale, scale)
		t.pivot_offset = tex.get_size() / 2.0
		t.position = (center - tex.get_size() / 2.0 + Vector2(off * 33 * scale, absf(off) * 3 * scale)).round()
		t.rotation = off * 0.07
		parent.add_child(t)


## Retrato de un Capo con marco de madera, del tamaño de una carta cuadrada.
func _portrait(id: String) -> Texture2D:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Pal.INK)
	img.fill_rect(Rect2i(1, 1, 30, 30), Pal.WOOD)
	img.fill_rect(Rect2i(1, 1, 30, 1), Pal.WOOD_LIGHT)
	img.fill_rect(Rect2i(3, 3, 26, 26), Pal.INK)
	img.fill_rect(Rect2i(4, 4, 24, 24), Pal.SMOKE.darkened(0.3))
	var icon := PixelArt.icon(id).get_image()
	icon.convert(Image.FORMAT_RGBA8)
	img.blend_rect(icon, Rect2i(0, 0, 24, 24), Vector2i(4, 4))
	return ImageTexture.create_from_image(img)


## El logo del juego: cada letra es una ficha de marfil y las dos O del medio van en rojo.
func _logo(parent: Control, center: Vector2, rows: int, k: int) -> void:
	const NAME := "DOMINOOM"
	var tile := Vector2i(roundi(13.4 * k), 18 * k)
	var gap := k + 1 if k > 2 else 1
	var per_row := NAME.length() / rows
	var total := Vector2(per_row * (tile.x + gap) - gap, rows * (tile.y + gap) - gap)
	var look: Dictionary = PixelArt.TILE_LOOKS[Tile.Enhancement.NONE]
	for i in NAME.length():
		var img := Image.create_empty(tile.x, tile.y, false, Image.FORMAT_RGBA8)
		img.fill(look["outline"])
		img.fill_rect(Rect2i(1, 1, tile.x - 2, tile.y - 2), look["side_dark"])
		img.fill_rect(Rect2i(1, 1, tile.x - 2, tile.y - 3), look["side"])
		img.fill_rect(Rect2i(1, 1, tile.x - 2, tile.y - 3 - k), look["face"])
		img.fill_rect(Rect2i(1, 1, tile.x - 2, 1), look["hl"])
		img.fill_rect(Rect2i(1, 1, 1, tile.y - 3 - k), look["hl"])
		img.fill_rect(Rect2i(tile.x - 2, 1, 1, tile.y - 3 - k), look["shade"])
		for c in [Vector2i(0, 0), Vector2i(tile.x - 1, 0), Vector2i(0, tile.y - 1), Vector2i(tile.x - 1, tile.y - 1)]:
			img.set_pixelv(c, Color.TRANSPARENT)
		var pos := (center - total / 2.0 + Vector2((i % per_row) * (tile.x + gap), (i / per_row) * (tile.y + gap))).round()
		var shadow := ColorRect.new()
		shadow.color = Color(0, 0, 0, 0.5)
		shadow.position = pos + Vector2(k, k)
		shadow.size = tile
		parent.add_child(shadow)
		var t := TextureRect.new()
		t.texture = ImageTexture.create_from_image(img)
		t.position = pos
		parent.add_child(t)
		var l := Label.new()
		l.text = NAME[i]
		l.add_theme_font_override("font", _font)
		l.add_theme_font_size_override("font_size", 16 * roundi(k * 1.34))
		l.add_theme_color_override("font_color", Pal.MULT if i == 5 or i == 6 else Pal.INK)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.position = pos
		l.size = Vector2(tile.x, tile.y - k * 2)
		parent.add_child(l)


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
