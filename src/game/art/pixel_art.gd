class_name PixelArt
extends RefCounted
## Generador de pixel art en tiempo de ejecución. Cada textura se dibuja píxel a píxel una sola vez
## y queda en caché. 1 píxel de textura = 1 píxel de la resolución base (640x360).

const TILE_THICKNESS := 3

static var _cache: Dictionary = {}

## Paleta de cada tipo de ficha: cuerpo, brillo, sombra, canto, canto oscuro, contorno, ranura.
const TILE_LOOKS := {
	Tile.Enhancement.NONE: {
		"face": Color("f4ead2"), "hl": Color("fffaf0"), "shade": Color("d8c8a4"), "side": Color("c9b08a"),
		"side_dark": Color("9c845f"), "outline": Color("2a1a12"), "groove": Color("b9a47e")},
	Tile.Enhancement.GOLD: {
		"face": Color("f5cf63"), "hl": Color("fff0a8"), "shade": Color("d9a93a"), "side": Color("c08a26"),
		"side_dark": Color("8a5f12"), "outline": Color("4a2e08"), "groove": Color("c79531")},
	Tile.Enhancement.GLASS: {
		"face": Color("cdeef7"), "hl": Color("ffffff"), "shade": Color("9fd0e0"), "side": Color("86bccf"),
		"side_dark": Color("5c97ab"), "outline": Color("1d4f66"), "groove": Color("a6d6e6")},
	Tile.Enhancement.FIRE: {
		"face": Color("ffd9a8"), "hl": Color("fff1d6"), "shade": Color("f2a35e"), "side": Color("e07a3a"),
		"side_dark": Color("a8461c"), "outline": Color("5c1a0c"), "groove": Color("f0b27a")},
	Tile.Enhancement.STONE: {
		"face": Color("aaa49a"), "hl": Color("c9c3b8"), "shade": Color("8b867c"), "side": Color("7a756c"),
		"side_dark": Color("57534c"), "outline": Color("2b2926"), "groove": Color("8e897f")},
}

const PIP_LAYOUT := {
	0: [], 1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8],
	6: [0, 2, 3, 5, 6, 8], 7: [0, 2, 3, 4, 5, 6, 8], 8: [0, 1, 2, 3, 5, 6, 7, 8],
	9: [0, 1, 2, 3, 4, 5, 6, 7, 8],
}


# ------------------------------------------------------------------ utilidades

static func _new_image(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	img.fill_rect(Rect2i(x, y, w, h), c)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, c)


static func _cached(key: String, maker: Callable) -> Texture2D:
	if not _cache.has(key):
		_cache[key] = ImageTexture.create_from_image(maker.call())
	return _cache[key]


## Cuerpo redondeado con canto inferior (grosor). Devuelve la imagen lista para dibujar encima.
static func _body(w: int, h: int, look: Dictionary, thickness: int = TILE_THICKNESS) -> Image:
	var img := _new_image(w, h + thickness)
	var total_h := h + thickness
	_rect(img, 0, 0, w, total_h, look["outline"])
	for p in [Vector2i(0, 0), Vector2i(w - 1, 0), Vector2i(0, total_h - 1), Vector2i(w - 1, total_h - 1)]:
		_px(img, p.x, p.y, Color.TRANSPARENT)
	_rect(img, 1, 1, w - 2, h - 2, look["face"])
	# Canto
	_rect(img, 1, h - 1, w - 2, thickness, look["side"])
	_rect(img, 1, total_h - 2, w - 2, 1, look["side_dark"])
	_rect(img, 1, h - 1, w - 2, 1, look["shade"])
	# Luz y sombra de la cara
	_rect(img, 2, 1, w - 4, 1, look["hl"])
	_rect(img, 1, 2, 1, h - 4, look["hl"])
	_rect(img, w - 2, 2, 1, h - 3, look["shade"])
	# Esquinas interiores redondeadas
	for p in [Vector2i(1, 1), Vector2i(w - 2, 1), Vector2i(1, total_h - 2), Vector2i(w - 2, total_h - 2)]:
		_px(img, p.x, p.y, look["outline"])
	return img


static func _pip(img: Image, x: int, y: int, c: Color) -> void:
	var light := c.lightened(0.4)
	var dark := c.darkened(0.35)
	_rect(img, x + 1, y, 2, 1, c)
	_rect(img, x, y + 1, 4, 2, c)
	_rect(img, x + 1, y + 3, 2, 1, dark)
	_px(img, x + 3, y + 2, dark)
	_px(img, x + 1, y + 1, light)


static func _pips(img: Image, value: int, origin: Vector2i, cols: Array, rows: Array, rotate: bool,
		muted: bool) -> void:
	if not PIP_LAYOUT.has(value):
		return
	var color: Color = Pal.PIP_COLORS.get(value, Pal.INK)
	if muted:
		color = color.lerp(Color("4a4640"), 0.55)
	for idx in PIP_LAYOUT[value]:
		var r: int = idx / 3
		var c: int = idx % 3
		if rotate:
			var nr := c
			c = 2 - r
			r = nr
		_pip(img, origin.x + cols[c], origin.y + rows[r], color)


static func _rivet(img: Image, x: int, y: int) -> void:
	_px(img, x, y, Pal.GOLD_LIGHT)
	_px(img, x + 1, y, Pal.GOLD)
	_px(img, x, y + 1, Pal.GOLD)
	_px(img, x + 1, y + 1, Pal.GOLD_DARK)


# ------------------------------------------------------------------ fichas

## Ficha boca arriba. `first` va arriba (vertical) o a la izquierda (horizontal).
static func tile(first: int, second: int, enhancement: int, horizontal: bool) -> Texture2D:
	var key := "tile_%d_%d_%d_%d" % [first, second, enhancement, int(horizontal)]
	return _cached(key, func(): return _make_tile(first, second, enhancement, horizontal))


static func _make_tile(first: int, second: int, enhancement: int, horizontal: bool) -> Image:
	var look: Dictionary = TILE_LOOKS.get(enhancement, TILE_LOOKS[Tile.Enhancement.NONE])
	var w := 42 if horizontal else 22
	var h := 22 if horizontal else 42
	var img := _body(w, h, look)
	var muted := enhancement == Tile.Enhancement.STONE
	if enhancement == Tile.Enhancement.STONE:
		var rng := RandomNumberGenerator.new()
		rng.seed = first * 31 + second * 7 + int(horizontal)
		for i in 26:
			_px(img, rng.randi_range(2, w - 3), rng.randi_range(2, h - 3), look["shade"].darkened(0.15))
	if horizontal:
		_rect(img, 20, 3, 1, h - 6, look["groove"])
		_rect(img, 21, 3, 1, h - 6, look["hl"])
		_pips(img, first, Vector2i(0, 0), [3, 8, 13], [3, 9, 15], true, muted)
		_pips(img, second, Vector2i(21, 0), [4, 9, 14], [3, 9, 15], true, muted)
		_rivet(img, 20, 10)
	else:
		_rect(img, 3, 20, w - 6, 1, look["groove"])
		_rect(img, 3, 21, w - 6, 1, look["hl"])
		_pips(img, first, Vector2i(0, 0), [3, 9, 15], [3, 8, 13], false, muted)
		_pips(img, second, Vector2i(0, 21), [3, 9, 15], [4, 9, 14], false, muted)
		_rivet(img, 10, 20)
	_decorate(img, enhancement, w, h)
	return img


static func _decorate(img: Image, enhancement: int, w: int, h: int) -> void:
	match enhancement:
		Tile.Enhancement.GOLD:
			for p in [Vector2i(3, 3), Vector2i(w - 4, h - 4)]:
				_px(img, p.x, p.y, Color.WHITE)
				_px(img, p.x - 1, p.y, Pal.GOLD_LIGHT)
				_px(img, p.x + 1, p.y, Pal.GOLD_LIGHT)
				_px(img, p.x, p.y - 1, Pal.GOLD_LIGHT)
				_px(img, p.x, p.y + 1, Pal.GOLD_LIGHT)
		Tile.Enhancement.GLASS:
			for i in 6:
				_px(img, 2 + i, 7 - i, Color(1, 1, 1, 0.9))
				_px(img, 2 + i, 9 - i, Color(1, 1, 1, 0.5))
		Tile.Enhancement.FIRE:
			for x in range(2, w - 2, 3):
				_px(img, x, h - 2, Pal.ORANGE)
				_px(img, x + 1, h - 3, Pal.GOLD)


## Ficha boca abajo (dorso bordó con rombo y remache).
static func tile_back(horizontal: bool = false) -> Texture2D:
	return _cached("back_%d" % int(horizontal), func():
		var w := 42 if horizontal else 22
		var h := 22 if horizontal else 42
		var look := {"face": Color("7a2230"), "hl": Color("a83b45"), "shade": Color("561520"),
				"side": Color("4a1019"), "side_dark": Color("2e0a10"), "outline": Color("1a0508"),
				"groove": Color("561520")}
		var img := _body(w, h, look)
		_rect(img, 3, 3, w - 6, 1, look["shade"])
		_rect(img, 3, h - 4, w - 6, 1, look["shade"])
		_rect(img, 3, 3, 1, h - 6, look["shade"])
		_rect(img, w - 4, 3, 1, h - 6, look["shade"])
		var cx := w / 2
		var cy := h / 2
		for i in 5:
			_px(img, cx - 1 - i, cy - 1 + i - 4, Pal.GOLD_DARK)
			_px(img, cx + i, cy - 1 + i - 4, Pal.GOLD_DARK)
			_px(img, cx - 1 - i, cy + 4 - i, Pal.GOLD_DARK)
			_px(img, cx + i, cy + 4 - i, Pal.GOLD_DARK)
		_rivet(img, cx - 1, cy - 1)
		return img)


# ------------------------------------------------------------------ paneles (9-slice)

## Panel genérico: contorno, relleno, brillo arriba, sombra abajo.
static func panel_texture(fill: Color, border: Color = Pal.INK, lip: int = 2) -> Texture2D:
	var key := "panel_%s_%s_%d" % [fill.to_html(), border.to_html(), lip]
	return _cached(key, func():
		var s := 12
		var img := _new_image(s, s + lip)
		_rect(img, 0, 0, s, s + lip, border)
		_rect(img, 1, 1, s - 2, s - 2, fill)
		_rect(img, 2, 1, s - 4, 1, fill.lightened(0.18))
		if lip > 0:
			_rect(img, 1, s - 1, s - 2, lip, fill.darkened(0.45))
		for p in [Vector2i(0, 0), Vector2i(s - 1, 0), Vector2i(0, s + lip - 1), Vector2i(s - 1, s + lip - 1)]:
			_px(img, p.x, p.y, Color.TRANSPARENT)
		return img)


static func panel_style(fill: Color, border: Color = Pal.INK, lip: int = 2, pad: int = 6) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = panel_texture(fill, border, lip)
	sb.texture_margin_left = 3
	sb.texture_margin_right = 3
	sb.texture_margin_top = 3
	sb.texture_margin_bottom = 3 + lip
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad + lip
	return sb


## Marco de madera (para la mesa y la pizarra). `inner` es el color del centro.
static func frame_texture(inner: Color) -> Texture2D:
	return _cached("frame_%s" % inner.to_html(), func():
		var s := 16
		var img := _new_image(s, s)
		_rect(img, 0, 0, s, s, Pal.WOOD_BLACK)
		_rect(img, 1, 1, s - 2, s - 2, Pal.WOOD)
		_rect(img, 1, 1, s - 2, 1, Pal.WOOD_SHINE)
		_rect(img, 1, 2, s - 2, 1, Pal.WOOD_LIGHT)
		_rect(img, 1, s - 2, s - 2, 1, Pal.WOOD_DARK)
		# vetas
		_px(img, 6, 3, Pal.WOOD_LIGHT)
		_px(img, 2, 8, Pal.WOOD_DARK)
		_px(img, 13, 10, Pal.WOOD_DARK)
		_rect(img, 4, 4, s - 8, s - 8, Pal.WOOD_BLACK)
		_rect(img, 5, 5, s - 10, s - 10, inner)
		_rect(img, 5, 5, s - 10, 1, inner.darkened(0.35))
		for p in [Vector2i(0, 0), Vector2i(s - 1, 0), Vector2i(0, s - 1), Vector2i(s - 1, s - 1)]:
			_px(img, p.x, p.y, Color.TRANSPARENT)
		return img)


static func frame_style(inner: Color, pad: int = 8) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = frame_texture(inner)
	for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		sb.set_texture_margin(side, 6)
		sb.set_content_margin(side, pad)
	return sb


## Botón con "labio" inferior que se hunde al presionarlo.
static func button_style(color: Color, state: String) -> StyleBoxTexture:
	var lip := 3
	var offset := 0
	var fill := color
	match state:
		"hover":
			fill = color.lightened(0.12)
		"pressed":
			lip = 1
			offset = 2
			fill = color.darkened(0.08)
		"disabled":
			fill = color.darkened(0.55).lerp(Pal.GRAY_DARK, 0.4)
			lip = 1
			offset = 2
	var key := "btn_%s_%d_%d" % [fill.to_html(), lip, offset]
	var tex := _cached(key, func():
		var s := 12
		var img := _new_image(s, s + 3)
		var top := offset
		_rect(img, 0, top, s, s + lip, Pal.INK)
		_rect(img, 1, top + 1, s - 2, s - 2, fill)
		_rect(img, 2, top + 1, s - 4, 1, fill.lightened(0.3))
		_rect(img, 1, top + s - 1, s - 2, lip, fill.darkened(0.45))
		for p in [Vector2i(0, top), Vector2i(s - 1, top), Vector2i(0, top + s + lip - 1), Vector2i(s - 1, top + s + lip - 1)]:
			_px(img, p.x, p.y, Color.TRANSPARENT)
		return img)
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 3
	sb.texture_margin_right = 3
	sb.texture_margin_top = 3
	sb.texture_margin_bottom = 6
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3 + offset
	sb.content_margin_bottom = 5 - offset
	return sb


## Textura de paño (ruido sutil) para repetir en mosaico.
static func felt_texture() -> Texture2D:
	return _cached("felt", func():
		var s := 48
		var img := _new_image(s, s)
		img.fill(Pal.FELT)
		var rng := RandomNumberGenerator.new()
		rng.seed = 1977
		for i in 220:
			var c := Pal.FELT_LIGHT if rng.randf() < 0.45 else Pal.FELT_DARK
			c.a = 0.55
			img.set_pixel(rng.randi_range(0, s - 1), rng.randi_range(0, s - 1), c)
		return img)


## Atril de madera donde se apoyan las fichas de la mano.
static func rack_texture(width: int) -> Texture2D:
	return _cached("rack_%d" % width, func():
		var h := 14
		var img := _new_image(width, h)
		_rect(img, 0, 0, width, h, Pal.WOOD_BLACK)
		_rect(img, 1, 1, width - 2, h - 2, Pal.WOOD)
		_rect(img, 1, 1, width - 2, 1, Pal.WOOD_SHINE)
		_rect(img, 1, 2, width - 2, 2, Pal.WOOD_LIGHT)
		_rect(img, 1, h - 3, width - 2, 2, Pal.WOOD_DARK)
		var rng := RandomNumberGenerator.new()
		rng.seed = width
		for i in width / 6:
			var x := rng.randi_range(3, width - 8)
			_rect(img, x, rng.randi_range(5, 9), rng.randi_range(3, 7), 1, Pal.WOOD_DARK)
		for p in [Vector2i(0, 0), Vector2i(width - 1, 0), Vector2i(0, h - 1), Vector2i(width - 1, h - 1)]:
			_px(img, p.x, p.y, Color.TRANSPARENT)
		return img)


## Partícula cuadrada (2x2) para chispas.
static func spark_texture() -> Texture2D:
	return _cached("spark", func():
		var img := _new_image(2, 2)
		img.fill(Color.WHITE)
		return img)


# ------------------------------------------------------------------ cartas (amuletos y estampitas)

const CARD_W := 34
const CARD_H := 44

## Carta de amuleto: marco del color de la rareza con el ícono 24x24 al centro.
static func amuleto_card(id: String, rarity: int) -> Texture2D:
	return _cached("am_%s" % id, func():
		var frame: Color = Pal.RARITY.get(rarity, Pal.RARITY[0])
		var img := _card_base(frame, Pal.CHARCOAL.lightened(0.05))
		_blit_icon(img, Icons.get_icon(id), 5, 6)
		return img)


## Estampita: marco dorado con arco en la parte superior.
static func estampita_card(id: String) -> Texture2D:
	return _cached("es_%s" % id, func():
		var img := _card_base(Pal.GOLD, Color("efe2c0"))
		# arco
		for x in range(3, CARD_W - 3):
			var dx := absf(x - (CARD_W - 1) / 2.0)
			var y := 3 + int(dx * dx / 40.0)
			_px(img, x, y, Pal.GOLD_DARK)
		_blit_icon(img, Icons.get_icon(id), 5, 8)
		return img)


## Tiza: barrita de tiza sobre fondo de pizarra con el nombre corto de la jugada.
static func tiza_card(jugada: int) -> Texture2D:
	return _cached("tiza_%d" % jugada, func():
		var img := _card_base(Pal.CHIPS, Pal.SLATE)
		_blit_icon(img, Icons.get_icon("tiza"), 5, 6)
		# marca de nivel: puntitos según el rango de la jugada
		for i in jugada + 1:
			_px(img, 4 + i * 3, CARD_H - 7, Pal.CHALK)
		return img)


static func _card_base(frame: Color, fill: Color) -> Image:
	var img := _new_image(CARD_W, CARD_H + 2)
	_rect(img, 0, 0, CARD_W, CARD_H + 2, Pal.INK)
	_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, frame)
	_rect(img, 1, CARD_H - 1, CARD_W - 2, 2, frame.darkened(0.5))
	_rect(img, 2, 1, CARD_W - 4, 1, frame.lightened(0.35))
	_rect(img, 3, 3, CARD_W - 6, CARD_H - 6, Pal.INK)
	_rect(img, 4, 4, CARD_W - 8, CARD_H - 8, fill)
	for p in [Vector2i(0, 0), Vector2i(CARD_W - 1, 0), Vector2i(0, CARD_H + 1), Vector2i(CARD_W - 1, CARD_H + 1)]:
		_px(img, p.x, p.y, Color.TRANSPARENT)
	return img


static func _blit_icon(img: Image, icon_img: Image, ox: int, oy: int) -> void:
	img.blend_rect(icon_img, Rect2i(0, 0, icon_img.get_width(), icon_img.get_height()), Vector2i(ox, oy))


## Ícono suelto (sin carta) escalado 1:1.
static func icon(id: String) -> Texture2D:
	return _cached("icon_%s" % id, func(): return Icons.get_icon(id).duplicate())


## Ranura vacía (marco punteado tenue).
static func empty_card() -> Texture2D:
	return _cached("empty_card", func():
		var img := _new_image(CARD_W, CARD_H + 2)
		var c := Color(Pal.CHALK, 0.18)
		for x in range(2, CARD_W - 2, 2):
			_px(img, x, 1, c)
			_px(img, x, CARD_H - 1, c)
		for y in range(2, CARD_H - 1, 2):
			_px(img, 1, y, c)
			_px(img, CARD_W - 2, y, c)
		return img)


## Sobre cerrado: carta con el ícono del sobre.
static func sobre_card(id: String) -> Texture2D:
	return _cached("sobre_%s" % id, func():
		var col: Color = {"fichas": Color("7a2230"), "estampitas": Pal.GOLD_DARK, "tizas": Pal.CHIPS_DARK}[id]
		var img := _card_base(col.lightened(0.15), col.darkened(0.35))
		_blit_icon(img, Icons.get_icon("sobre_%s" % id), 5, 10)
		# franja diagonal decorativa
		for i in 8:
			_px(img, 5 + i, 6 + i / 2, Pal.GOLD_LIGHT)
		return img)
