class_name PixelArt
extends RefCounted
## Generador de pixel art en tiempo de ejecución. Cada textura se dibuja píxel a píxel una sola vez
## y queda en caché. 1 píxel de textura = 1 píxel de la resolución base (640x360).

const TILE_THICKNESS := 3

static var _cache: Dictionary = {}
## Cartas con el diseño anterior (Opciones). Si es false se usan las de CardArt2.
static var classic_cards := false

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
	# Fuego: cara rosada con canto rojo intenso y llamas abajo (bien distinta de la dorada)
	Tile.Enhancement.FIRE: {
		"face": Color("ffd6c4"), "hl": Color("fff1ea"), "shade": Color("f4a58a"), "side": Color("d2341f"),
		"side_dark": Color("861509"), "outline": Color("4a0805"), "groove": Color("f2a088")},
	# Piedra: pizarra clara y fría con grietas; se ve "viva" para no confundirse con una ficha apagada
	Tile.Enhancement.STONE: {
		"face": Color("cfd6df"), "hl": Color("eef2f6"), "shade": Color("a3adba"), "side": Color("7c8797"),
		"side_dark": Color("525c6b"), "outline": Color("1f2530"), "groove": Color("a9b3c0")},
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
	var muted := false
	if enhancement == Tile.Enhancement.FIRE:
		# Lenguas de fuego que suben desde el borde inferior (debajo de los puntos)
		var heights := [2, 4, 6, 3, 5, 7, 4, 2, 5, 3]
		for x in range(2, w - 2):
			var fh: int = heights[x % heights.size()]
			for k in fh:
				var col: Color = Color("c8231a") if k < fh * 0.4 else (Pal.ORANGE if k < fh * 0.8 else Pal.GOLD_LIGHT)
				_px(img, x, h - 3 - k, col)
	if enhancement == Tile.Enhancement.STONE:
		# Vetas y grietas de la piedra (deterministas por ficha)
		var rng := RandomNumberGenerator.new()
		rng.seed = first * 31 + second * 7 + int(horizontal)
		for i in 14:
			_px(img, rng.randi_range(3, w - 4), rng.randi_range(3, h - 4), look["shade"])
		for c in 2:
			var x := rng.randi_range(4, w - 6)
			var y := rng.randi_range(4, h - 6)
			for step in 6:
				_px(img, x, y, Color("5f6a7a"))
				_px(img, x + 1, y, look["hl"])
				x += rng.randi_range(-1, 1)
				y += 1
				if x < 3 or x > w - 4 or y > h - 4:
					break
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


# ------------------------------------------------------------------ cartas
# Anatomía de una carta (38x52 + 2 de espesor):
#   marco biselado de 3 px con remaches en las esquinas · ventana de 28x28 con fondo tramado
#   (dither Bayer) y patrón según el tipo · ícono con sombra · placa inferior con gemas de rareza
#   o un dibujo de la jugada.

const CARD_W := 38
const CARD_H := 52
const WIN := Rect2i(5, 5, 28, 28)
const PLAQUE := Rect2i(5, 37, 28, 11)
const BAYER := [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


static func _bayer(x: int, y: int) -> float:
	return BAYER[y % 4][x % 4] / 16.0


## Cuerpo de la carta: marco, ventana vacía y placa.
static func _card_shell(frame: Color, plaque: Color, rivet: Color = Pal.GOLD) -> Image:
	var img := _new_image(CARD_W, CARD_H + 2)
	_rect(img, 1, 0, CARD_W - 2, CARD_H + 2, Pal.INK)
	_rect(img, 0, 1, CARD_W, CARD_H, Pal.INK)
	_rect(img, 1, 1, CARD_W - 2, CARD_H - 2, frame)
	# espesor
	_rect(img, 1, CARD_H - 1, CARD_W - 2, 2, frame.darkened(0.55))
	_rect(img, 2, CARD_H - 1, CARD_W - 4, 1, frame.darkened(0.4))
	# bisel
	_rect(img, 2, 1, CARD_W - 4, 1, frame.lightened(0.45))
	_rect(img, 1, 2, 1, CARD_H - 4, frame.lightened(0.2))
	_rect(img, CARD_W - 2, 2, 1, CARD_H - 4, frame.darkened(0.25))
	_rect(img, 2, CARD_H - 2, CARD_W - 4, 1, frame.darkened(0.3))
	# línea grabada
	_rect(img, 3, 3, CARD_W - 6, 1, frame.darkened(0.25))
	_rect(img, 3, 3, 1, CARD_H - 6, frame.darkened(0.25))
	_rect(img, 3, CARD_H - 4, CARD_W - 6, 1, frame.lightened(0.15))
	_rect(img, CARD_W - 4, 3, 1, CARD_H - 6, frame.lightened(0.15))
	# ventana y placa
	_rect(img, WIN.position.x - 1, WIN.position.y - 1, WIN.size.x + 2, WIN.size.y + 2, Pal.INK)
	_rect(img, PLAQUE.position.x - 1, PLAQUE.position.y - 1, PLAQUE.size.x + 2, PLAQUE.size.y + 2, Pal.INK)
	_rect(img, PLAQUE.position.x, PLAQUE.position.y, PLAQUE.size.x, PLAQUE.size.y, plaque)
	_rect(img, PLAQUE.position.x, PLAQUE.position.y, PLAQUE.size.x, 1, plaque.lightened(0.25))
	_rect(img, PLAQUE.position.x, PLAQUE.end.y - 1, PLAQUE.size.x, 1, plaque.darkened(0.3))
	# remaches
	for p in [Vector2i(1, 1), Vector2i(CARD_W - 4, 1), Vector2i(1, CARD_H - 5), Vector2i(CARD_W - 4, CARD_H - 5)]:
		_rect(img, p.x, p.y, 3, 3, Pal.INK)
		_px(img, p.x + 1, p.y + 1, rivet)
		_px(img, p.x + 1, p.y, rivet.lightened(0.4))
	return img


## Fondo de la ventana: degradé radial en 3 tonos con dither y un patrón según el tipo.
static func _window(img: Image, light: Color, dark: Color, pattern: String, seed_value: int = 0) -> void:
	var tones := [dark, dark.lerp(light, 0.5), light]
	var cx := WIN.position.x + WIN.size.x / 2.0 - 0.5
	var cy := WIN.position.y + WIN.size.y / 2.0 - 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in range(WIN.position.y, WIN.end.y):
		for x in range(WIN.position.x, WIN.end.x):
			var d := Vector2((x - cx) / 15.0, (y - cy) / 15.0).length()
			var level := clampf(1.0 - d, 0.0, 1.0) * 2.0 + 0.25
			var idx := clampi(int(level + (_bayer(x, y) - 0.5) * 0.7), 0, 2)
			var c: Color = tones[idx]
			match pattern:
				"diamonds":
					if (x + y) % 8 == 0 or (x - y + 64) % 8 == 0:
						c = c.lightened(0.09)
				"rays":
					var ang := atan2(y - (cy + 4), x - cx)
					if int(floor((ang + PI) / (PI / 8.0))) % 2 == 0:
						c = c.lerp(Pal.GOLD_LIGHT, 0.35)
				"slate":
					if (y - WIN.position.y) % 7 == 3 and rng.randf() < 0.6:
						c = c.lightened(0.1)
				"foil":
					if (x + y * 2) % 9 < 2:
						c = c.lightened(0.25)
			img.set_pixel(x, y, c)
	# viñeta interior arriba (sombra del marco)
	for x in range(WIN.position.x, WIN.end.x):
		img.set_pixel(x, WIN.position.y, img.get_pixel(x, WIN.position.y).darkened(0.35))


## Ícono centrado en la ventana, con sombra.
static func _window_icon(img: Image, icon_img: Image, dy: int = 0) -> void:
	var ox := WIN.position.x + (WIN.size.x - icon_img.get_width()) / 2
	var oy := WIN.position.y + (WIN.size.y - icon_img.get_height()) / 2 + dy
	for y in icon_img.get_height():
		for x in icon_img.get_width():
			if icon_img.get_pixel(x, y).a > 0.5:
				var px := ox + x + 1
				var py := oy + y + 2
				if WIN.has_point(Vector2i(px, py)):
					img.set_pixel(px, py, img.get_pixel(px, py).darkened(0.45))
	_blit_icon(img, icon_img, ox, oy)


## Gemas de rareza en la placa (1 a 4): rombos facetados de 7x7.
static func _gems(img: Image, count: int, color: Color) -> void:
	var step := 7
	var total := count * step - 1
	var x0 := PLAQUE.position.x + (PLAQUE.size.x - total) / 2
	var y0 := PLAQUE.position.y + 2
	for i in count:
		var cx := x0 + i * step + 3
		for row in 7:
			var half := 3 - absi(row - 3)
			_rect(img, cx - half, y0 + row, half * 2 + 1, 1, Pal.INK)
		for row in range(1, 6):
			var half := 2 - absi(row - 3)
			for dx in range(-half, half + 1):
				var c := color
				if row < 3:
					c = color.lightened(0.25) if dx <= 0 else color
				elif row > 3:
					c = color.darkened(0.3)
				elif dx > 0:
					c = color.darkened(0.15)
				_px(img, cx + dx, y0 + row, c)
		_px(img, cx - 1, y0 + 2, Pal.WHITE)


## Estrellita de 5 puntas en miniatura (5x5).
static func _star(img: Image, x: int, y: int, c: Color) -> void:
	_px(img, x + 2, y, c)
	_rect(img, x, y + 1, 5, 1, c)
	_rect(img, x + 1, y + 2, 3, 1, c)
	_px(img, x + 1, y + 3, c)
	_px(img, x + 3, y + 3, c)
	_px(img, x + 2, y + 2, c.lightened(0.5))


## Ficha en miniatura (4x9) para dibujar jugadas en la placa.
static func _mini_tile(img: Image, x: int, y: int, top: Color, bottom: Color, face: Color = Pal.IVORY) -> void:
	_rect(img, x, y, 4, 9, Pal.INK)
	_rect(img, x + 1, y + 1, 2, 7, face)
	_px(img, x + 1, y + 4, face.darkened(0.25))
	_px(img, x + 2, y + 4, face.darkened(0.25))
	_px(img, x + 1, y + 2, top)
	_px(img, x + 2, y + 6, bottom)


## Dibujo de la jugada en la placa de la tiza.
static func _jugada_glyph(img: Image, jugada: int) -> void:
	var y := PLAQUE.position.y + 1
	var red := Pal.PIP_COLORS[3]
	var blue := Pal.PIP_COLORS[1]
	var green := Pal.PIP_COLORS[2]
	var gold := Pal.GOLD
	var tiles: Array = []  # [top, bottom, dy, face]
	match jugada:
		Scoring.Jugada.SUELTA:
			tiles = [[blue, green, 0, Pal.IVORY]]
		Scoring.Jugada.PAREJA:
			tiles = [[blue, green, 0, Pal.IVORY], [green, red, 0, Pal.IVORY]]
		Scoring.Jugada.DOBLE:
			tiles = [[red, red, 0, Pal.GOLD_LIGHT]]
		Scoring.Jugada.TRIO:
			tiles = [[blue, green, 0, Pal.IVORY], [green, red, 0, Pal.IVORY], [red, blue, 0, Pal.IVORY]]
		Scoring.Jugada.PALO:
			tiles = [[red, blue, 0, Pal.IVORY], [red, green, 0, Pal.IVORY], [red, red, 0, Pal.IVORY]]
		Scoring.Jugada.ESCALERA:
			tiles = [[blue, green, 2, Pal.IVORY], [green, red, 1, Pal.IVORY], [red, gold, 0, Pal.IVORY]]
		Scoring.Jugada.DOBLE_DOBLE:
			tiles = [[blue, blue, 0, Pal.GOLD_LIGHT], [red, red, 0, Pal.GOLD_LIGHT]]
		Scoring.Jugada.CAPICUA:
			tiles = [[gold, blue, 0, Pal.IVORY], [blue, red, 0, Pal.IVORY], [red, gold, 0, Pal.IVORY]]
		Scoring.Jugada.CAPICUA_REAL:
			tiles = [[gold, blue, 0, Pal.IVORY], [blue, blue, 0, Pal.GOLD_LIGHT], [blue, gold, 0, Pal.IVORY]]
	var total := tiles.size() * 5 - 1
	var x := PLAQUE.position.x + (PLAQUE.size.x - total) / 2
	for t in tiles:
		_mini_tile(img, x, y + 1 - int(t[2]) + 1 - 1, t[0], t[1], t[3])
		x += 5
	if jugada == Scoring.Jugada.CAPICUA_REAL:
		# coronita
		_px(img, PLAQUE.end.x - 3, PLAQUE.position.y + 1, Pal.GOLD_LIGHT)
		_px(img, PLAQUE.position.x + 2, PLAQUE.position.y + 1, Pal.GOLD_LIGHT)


## Carta de amuleto: marco del color de la rareza, fondo con rombos y gemas de rareza.
static func amuleto_card(id: String, rarity: int) -> Texture2D:
	if not classic_cards:
		return _cached("v2_am_%s" % id, func(): return CardArt2.amuleto(id, rarity))
	return _cached("am_%s" % id, func():
		var col: Color = Pal.RARITY.get(rarity, Pal.RARITY[0])
		var frame := col if rarity < 3 else Pal.GOLD
		var rivet := Pal.GOLD if rarity < 3 else Pal.NEON_PURPLE.lightened(0.3)
		var img := _card_shell(frame, Pal.CHARCOAL, rivet)
		_window(img, col.lerp(Pal.CHALK, 0.25).darkened(0.25), Pal.SLATE.lerp(col, 0.22), "diamonds", id.hash())
		_window_icon(img, Icons.get_icon(id))
		if rarity >= 2:
			var trim := Pal.GOLD_LIGHT if rarity == 2 else Pal.NEON_PURPLE.lightened(0.2)
			var r := WIN.grow(2)
			_rect(img, r.position.x, r.position.y, r.size.x, 1, trim)
			_rect(img, r.position.x, r.end.y - 1, r.size.x, 1, trim.darkened(0.3))
			_rect(img, r.position.x, r.position.y, 1, r.size.y, trim.darkened(0.1))
			_rect(img, r.end.x - 1, r.position.y, 1, r.size.y, trim.darkened(0.3))
			# joya en el centro del marco superior
			var gx := CARD_W / 2
			_rect(img, gx - 2, 0, 4, 4, Pal.INK)
			_rect(img, gx - 1, 1, 2, 2, trim)
			_px(img, gx - 1, 1, Pal.WHITE)
		_gems(img, rarity + 1, col.lightened(0.15))
		return img)


## Estampita: estilo de estampita religiosa (marco dorado, rayos de luz, placa crema con estrellitas).
static func estampita_card(id: String) -> Texture2D:
	if not classic_cards:
		return _cached("v2_es_%s" % id, func(): return CardArt2.estampita(id))
	return _cached("es_%s" % id, func():
		# Marco rosa de estampita (distinto del dorado de los legendarios)
		var img := _card_shell(Color("d8607e"), Color("efe2c0"), Pal.MULT)
		_window(img, Color("fff3d0"), Color("c9a86a"), "rays", id.hash())
		# arco superior
		for x in range(WIN.position.x, WIN.end.x):
			var dx := absf(x - (WIN.position.x + WIN.size.x / 2.0 - 0.5))
			var top := WIN.position.y + int(dx * dx / 28.0)
			for y in range(WIN.position.y, mini(top, WIN.end.y)):
				img.set_pixel(x, y, Pal.GOLD_DARK)
			if top < WIN.end.y:
				img.set_pixel(x, top, Pal.GOLD_LIGHT)
		_window_icon(img, Icons.get_icon(id), 2)
		for i in 3:
			_star(img, PLAQUE.position.x + 4 + i * 8, PLAQUE.position.y + 3, Pal.GOLD_DARK if i != 1 else Pal.MULT)
		return img)


## Tiza: pizarra con la barrita de tiza y, en la placa, un dibujito de la jugada que sube.
static func tiza_card(jugada: int) -> Texture2D:
	if not classic_cards:
		return _cached("v2_tiza_%d" % jugada, func(): return CardArt2.tiza(jugada))
	return _cached("tiza_%d" % jugada, func():
		# Marco de tiza blanca (distinto del azul de los amuletos comunes)
		var img := _card_shell(Color("d6e2df"), Pal.SLATE, Pal.CHALK)
		_window(img, Pal.SLATE_LIGHT.lightened(0.25), Pal.SLATE, "slate", jugada)
		# garabato de tiza en el fondo
		for i in 6:
			_px(img, WIN.position.x + 3 + i * 4, WIN.end.y - 4 - (i % 2), Color(Pal.CHALK, 0.5))
		_window_icon(img, Icons.get_icon("tiza"))
		_jugada_glyph(img, jugada)
		return img)


## Sobre cerrado: borde superior dentado, fondo metalizado y abanico de cartas en la placa.
static func sobre_card(id: String) -> Texture2D:
	if not classic_cards:
		return _cached("v2_sobre_%s" % id, func(): return CardArt2.sobre(id))
	return _cached("sobre_%s" % id, func():
		var col: Color = {"fichas": Color("8a2a3a"), "estampitas": Pal.GOLD_DARK, "tizas": Pal.CHIPS_DARK}[id]
		var img := _card_shell(col.lightened(0.15), col.darkened(0.45), Pal.GOLD_LIGHT)
		_window(img, col.lightened(0.35), col.darkened(0.3), "foil", id.hash())
		_window_icon(img, Icons.get_icon("sobre_%s" % id))
		# borde dentado (sobre cerrado a presión)
		for x in CARD_W:
			if x % 4 < 2:
				img.set_pixel(x, 0, Color.TRANSPARENT)
				if x > 0 and x < CARD_W - 1:
					img.set_pixel(x, 1, Pal.INK)
		# abanico de 3 cartas
		var bx := PLAQUE.position.x + 9
		var by := PLAQUE.position.y + 2
		for i in 3:
			_rect(img, bx + i * 3, by + (1 if i != 1 else 0), 5, 7, Pal.INK)
			_rect(img, bx + i * 3 + 1, by + 1 + (1 if i != 1 else 0), 3, 5, [Pal.MULT_LIGHT, Pal.GOLD_LIGHT, Pal.CHIPS_LIGHT][i])
		return img)


## Pacto: un contrato de pergamino con sello de lacre.
static func pacto_card(id: String) -> Texture2D:
	if not classic_cards:
		return _cached("v2_pa_%s" % id, func(): return CardArt2.pacto(id))
	return _cached("pa_%s" % id, func():
		var wax := Color("a8202c")
		var img := _card_shell(Color("5a1a22"), Color("e8d8b0"), Pal.GOLD_DARK)
		_window(img, Color("f2e4bc"), Color("b89860"), "slate", id.hash())
		_window_icon(img, Icons.get_icon(Pactos.DEFS[id]["icon"]), -1)
		# renglones del contrato en la placa
		for i in 3:
			_rect(img, PLAQUE.position.x + 3, PLAQUE.position.y + 2 + i * 3, 14 - i * 3, 1, Color("8a6a40"))
		# sello de lacre
		var cx := PLAQUE.end.x - 6
		var cy := PLAQUE.position.y + 5
		for y in range(-4, 5):
			for x in range(-4, 5):
				var d := Vector2(x, y).length()
				if d <= 4.2:
					img.set_pixel(cx + x, cy + y, Pal.INK if d > 3.4 else (wax.lightened(0.25) if x + y < -2 else wax))
		_rect(img, cx - 1, cy - 1, 3, 3, wax.darkened(0.35))
		_px(img, cx, cy, Pal.GOLD)
		return img)


## Juego inicial: la caja de madera del dominó, con el color del juego.
static func juego_card(id: String) -> Texture2D:
	return _cached("ju_%s" % id, func():
		var col := Color(Juegos.DEFS[id]["color"])
		var img := _card_shell(Pal.WOOD_DARK, Pal.WOOD, Pal.GOLD)
		_window(img, col.lerp(Pal.CHALK, 0.3), Pal.SLATE.lerp(col, 0.35), "diamonds", id.hash())
		# caja con tapa corrediza y dos fichas asomando
		var bx := WIN.position.x + 4
		var by := WIN.position.y + 9
		_mini_tile(img, bx + 5, by - 6, Pal.PIP_COLORS[6], Pal.PIP_COLORS[6])
		_mini_tile(img, bx + 12, by - 7, Pal.PIP_COLORS[9 if id == "nueve" else 3], Pal.PIP_COLORS[1])
		_rect(img, bx - 1, by - 1, 22, 16, Pal.INK)
		_rect(img, bx, by, 20, 14, Pal.WOOD)
		_rect(img, bx, by, 20, 1, Pal.WOOD_LIGHT)
		_rect(img, bx, by + 4, 20, 10, col.darkened(0.15))
		_rect(img, bx, by + 4, 20, 1, col.lightened(0.3))
		_rect(img, bx + 8, by + 8, 4, 2, Pal.GOLD)
		_rect(img, bx, by + 13, 20, 1, Pal.WOOD_DARK)
		for i in 3:
			_star(img, PLAQUE.position.x + 4 + i * 8, PLAQUE.position.y + 3, col.lightened(0.2) if i == 1 else Pal.GOLD)
		return img)


static func _blit_icon(img: Image, icon_img: Image, ox: int, oy: int) -> void:
	img.blend_rect(icon_img, Rect2i(0, 0, icon_img.get_width(), icon_img.get_height()), Vector2i(ox, oy))


## Ícono suelto (sin carta) escalado 1:1.
static func icon(id: String) -> Texture2D:
	return _cached("icon_%s" % id, func(): return Icons.get_icon(id).duplicate())


## Ranura vacía (marco punteado tenue).
## Trofeo chiquito (10x10) para la lista de logros.
static func mini_trophy(got: bool) -> Texture2D:
	return _cached("trophy_%s" % got, func():
		var img := _new_image(10, 10)
		var c := Pal.GOLD if got else Pal.GRAY_DARK
		var hi := Pal.GOLD_LIGHT if got else Pal.GRAY
		_rect(img, 1, 0, 8, 1, Pal.INK)
		_rect(img, 0, 1, 10, 4, Pal.INK)
		_rect(img, 1, 5, 8, 1, Pal.INK)
		_rect(img, 2, 1, 6, 4, c)
		_rect(img, 3, 5, 4, 1, c)
		_px(img, 1, 2, c)
		_px(img, 8, 2, c)
		_rect(img, 3, 1, 1, 3, hi)
		_rect(img, 3, 6, 4, 2, Pal.INK)
		_rect(img, 4, 6, 2, 2, c.darkened(0.2))
		_rect(img, 2, 8, 6, 2, Pal.INK)
		_rect(img, 3, 8, 4, 1, c.darkened(0.3))
		return img)


## Candado (11x13) para las fichas trabadas por El Escribano.
static func padlock() -> Texture2D:
	return _cached("padlock", func():
		var img := _new_image(11, 13)
		# arco
		_rect(img, 2, 0, 7, 1, Pal.INK)
		_rect(img, 1, 1, 2, 5, Pal.INK)
		_rect(img, 8, 1, 2, 5, Pal.INK)
		_rect(img, 3, 1, 5, 1, Pal.GRAY_LIGHT)
		_rect(img, 2, 2, 1, 4, Pal.GRAY_LIGHT)
		_rect(img, 8, 2, 1, 4, Pal.GRAY)
		# cuerpo
		_rect(img, 0, 5, 11, 8, Pal.INK)
		_rect(img, 1, 6, 9, 6, Pal.GOLD)
		_rect(img, 1, 6, 9, 1, Pal.GOLD_LIGHT)
		_rect(img, 1, 11, 9, 1, Pal.GOLD_DARK)
		_rect(img, 5, 8, 1, 2, Pal.INK)
		_px(img, 5, 7, Pal.INK)
		return img)


static func empty_card() -> Texture2D:
	return _cached("empty_card", func():
		var img := _new_image(CARD_W, CARD_H + 2)
		var c := Color(Pal.CHALK, 0.22)
		for x in range(2, CARD_W - 2, 2):
			_px(img, x, 1, c)
			_px(img, x, CARD_H - 1, c)
		for y in range(2, CARD_H - 1, 2):
			_px(img, 1, y, c)
			_px(img, CARD_W - 2, y, c)
		var mx := CARD_W / 2
		var my := CARD_H / 2
		for i in range(-2, 3):
			_px(img, mx + i, my, c)
			_px(img, mx, my + i, c)
		return img)
