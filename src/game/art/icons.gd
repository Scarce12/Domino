class_name Icons
extends RefCounted
## Íconos de 24x24 dibujados con primitivas de pixel art. Después de dibujar se aplica un pase
## automático de volumen (luz arriba, sombra abajo) y contorno negro, para que todos compartan estilo.

const SIZE := 24
const SKIN := Color("e0a878")
const SKIN_DARK := Color("b8794e")

static var _cache: Dictionary = {}

## Dígitos y símbolos de 3x5 para escribir dentro de los íconos.
const GLYPHS := {
	"0": ["###", "#.#", "#.#", "#.#", "###"], "1": [".#.", "##.", ".#.", ".#.", "###"],
	"2": ["###", "..#", "###", "#..", "###"], "3": ["###", "..#", ".##", "..#", "###"],
	"4": ["#.#", "#.#", "###", "..#", "..#"], "5": ["###", "#..", "###", "..#", "###"],
	"6": ["###", "#..", "###", "#.#", "###"], "7": ["###", "..#", ".#.", ".#.", ".#."],
	"8": ["###", "#.#", "###", "#.#", "###"], "9": ["###", "#.#", "###", "..#", "###"],
	"$": [".#.", "###", "##.", ".##", "###"], "x": ["...", "#.#", ".#.", "#.#", "..."],
	"+": ["...", ".#.", "###", ".#.", "..."],
}


static func get_icon(id: String) -> Image:
	if not _cache.has(id):
		var img := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		var drawn := _draw(id, img)
		if not drawn:
			_text(img, 9, 9, "?" if not GLYPHS.has("?") else "?", Pal.GRAY)
			_circle(img, 12, 12, 7, Pal.GRAY_DARK)
		_finish(img)
		_cache[id] = img
	return _cache[id]


# ------------------------------------------------------------------ primitivas

static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE and y < SIZE:
		img.set_pixel(x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_px(img, xx, yy, c)


static func _circle(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in SIZE:
		for x in SIZE:
			var dx := x - cx
			var dy := y - cy
			if dx * dx + dy * dy <= r * r + r * 0.6:
				img.set_pixel(x, y, c)


static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, c: Color) -> void:
	for y in SIZE:
		for x in SIZE:
			var dx := (x - cx) / rx
			var dy := (y - cy) / ry
			if dx * dx + dy * dy <= 1.05:
				img.set_pixel(x, y, c)


static func _ring(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in SIZE:
		for x in SIZE:
			var d := Vector2(x - cx, y - cy).length()
			if absf(d - r) < 0.6:
				img.set_pixel(x, y, c)


static func _line(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color, thick: int = 1) -> void:
	var dx := absi(x1 - x0)
	var dy := -absi(y1 - y0)
	var sx := 1 if x0 < x1 else -1
	var sy := 1 if y0 < y1 else -1
	var err := dx + dy
	while true:
		_rect(img, x0, y0, thick, thick, c)
		if x0 == x1 and y0 == y1:
			break
		var e2 := 2 * err
		if e2 >= dy:
			err += dy
			x0 += sx
		if e2 <= dx:
			err += dx
			y0 += sy


static func _poly(img: Image, pts: Array, c: Color) -> void:
	var poly := PackedVector2Array()
	for p in pts:
		poly.append(Vector2(p[0], p[1]))
	for y in SIZE:
		for x in SIZE:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), poly):
				img.set_pixel(x, y, c)


static func _text(img: Image, x: int, y: int, text: String, c: Color, scale: int = 1) -> void:
	for ch in text:
		if GLYPHS.has(ch):
			var g: Array = GLYPHS[ch]
			for row in g.size():
				for col in 3:
					if g[row][col] == "#":
						_rect(img, x + col * scale, y + row * scale, scale, scale, c)
		x += 4 * scale


## Mini ficha vertical de 8x15 con puntos de 1 píxel.
static func _domino(img: Image, x: int, y: int, a: int, b: int, face: Color = Pal.IVORY) -> void:
	_rect(img, x, y, 8, 15, face)
	_rect(img, x + 1, y + 7, 6, 1, face.darkened(0.25))
	_mini_pips(img, x, y, a)
	_mini_pips(img, x, y + 8, b)


static func _mini_pips(img: Image, x: int, y: int, v: int) -> void:
	var spots := {0: [], 1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8],
		6: [0, 2, 3, 5, 6, 8]}
	var c: Color = Pal.PIP_COLORS.get(v, Pal.INK)
	for idx in spots.get(v, []):
		_px(img, x + 2 + (idx % 3) * 2, y + 1 + (idx / 3) * 2, c)


## Pase final: volumen (luz arriba-izquierda, sombra abajo-derecha) y contorno negro.
static func _finish(img: Image) -> void:
	var src := img.duplicate() as Image
	for y in SIZE:
		for x in SIZE:
			var c := src.get_pixel(x, y)
			if c.a < 0.5 or c == Pal.INK:
				continue
			var up := _alpha(src, x, y - 1)
			var down := _alpha(src, x, y + 1)
			var right := _alpha(src, x + 1, y)
			if up < 0.5:
				img.set_pixel(x, y, c.lightened(0.28))
			elif down < 0.5 or right < 0.5:
				img.set_pixel(x, y, c.darkened(0.22))
	var shaded := img.duplicate() as Image
	for y in SIZE:
		for x in SIZE:
			if _alpha(shaded, x, y) > 0.5:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if _alpha(shaded, x + d.x, y + d.y) > 0.5:
					img.set_pixel(x, y, Pal.INK)
					break


static func _alpha(img: Image, x: int, y: int) -> float:
	if x < 0 or y < 0 or x >= SIZE or y >= SIZE:
		return 0.0
	return img.get_pixel(x, y).a


# ------------------------------------------------------------------ caras (rivales y capos)

static func _face(img: Image, hair: Color = Pal.WOOD_DARK) -> void:
	_rect(img, 6, 21, 12, 3, Pal.CHARCOAL.lightened(0.2))   # hombros
	_rect(img, 10, 17, 4, 4, SKIN_DARK)                     # cuello
	_ellipse(img, 12, 12, 6, 7, SKIN)
	_rect(img, 6, 6, 12, 3, hair)
	_px(img, 9, 12, Pal.INK)
	_px(img, 14, 12, Pal.INK)
	_px(img, 11, 14, SKIN_DARK)


static func _mouth(img: Image, c: Color = Color("7a3b2a")) -> void:
	_rect(img, 10, 16, 4, 1, c)


static func _hat(img: Image, c: Color, brim: Color) -> void:
	_rect(img, 7, 2, 10, 5, c)
	_rect(img, 7, 5, 10, 1, brim)
	_rect(img, 4, 7, 16, 1, c)


# ------------------------------------------------------------------ catálogo de dibujos

static func _draw(id: String, img: Image) -> bool:
	match id:
		# ---- amuletos comunes
		"ficha_de_la_suerte":
			for p in [[9, 8], [15, 8], [9, 14], [15, 14]]:
				_circle(img, p[0], p[1], 3.6, Color("3c9a4a"))
			_circle(img, 12, 11, 2, Color("7fc36a"))
			_line(img, 12, 15, 17, 22, Color("1f5039"), 2)
		"el_contador":
			_rect(img, 3, 4, 18, 17, Pal.WOOD)
			_rect(img, 5, 6, 14, 13, Color("2b1810"))
			for row in 3:
				_rect(img, 5, 8 + row * 4, 14, 1, Pal.GRAY_LIGHT)
				for b in [0, 1, 2]:
					var bx: int = [6, 9, 15][b] + (row % 2) * 2
					_circle(img, bx, 8 + row * 4, 1.2, [Pal.MULT, Pal.GOLD, Pal.CHIPS][row])
		"mate_cocido":
			_rect(img, 5, 9, 11, 12, Pal.IVORY)
			_rect(img, 6, 10, 9, 2, Color("8a5a2a"))
			_ring(img, 17, 14, 3, Pal.IVORY)
			for i in 3:
				_line(img, 7 + i * 3, 7, 8 + i * 3, 3, Pal.GRAY_LIGHT)
		"la_blanca":
			_rect(img, 7, 2, 10, 20, Pal.IVORY)
			_rect(img, 8, 11, 8, 1, Pal.IVORY_SHADE)
			_px(img, 19, 4, Pal.WHITE)
			_rect(img, 18, 5, 3, 1, Pal.WHITE)
			_px(img, 19, 6, Pal.WHITE)
		"cinco_de_oro":
			_circle(img, 12, 12, 9, Pal.GOLD)
			_ring(img, 12, 12, 7, Pal.GOLD_DARK)
			_text(img, 11, 10, "5", Pal.GOLD_DARK)
		"plata_dulce":
			_poly(img, [[2, 8], [7, 12], [2, 16]], Pal.NEON_PINK)
			_poly(img, [[22, 8], [17, 12], [22, 16]], Pal.NEON_PINK)
			_ellipse(img, 12, 12, 6, 5, Color("e05090"))
			_text(img, 11, 10, "$", Pal.GOLD_LIGHT)
		"vino_tinto":
			_ellipse(img, 12, 8, 6, 6, Color("d8e8ee"))
			_ellipse(img, 12, 9, 5, 4, Color("8e1d2c"))
			_rect(img, 11, 13, 2, 6, Color("d8e8ee"))
			_ellipse(img, 12, 20, 5, 1.5, Color("d8e8ee"))
		"dos_gotas":
			for cx in [8, 16]:
				_circle(img, cx, 15, 4, Pal.CHIPS)
				_poly(img, [[cx - 3, 14], [cx, 6], [cx + 3, 14]], Pal.CHIPS)
		"trebol":
			for p in [[12, 7], [8, 13], [16, 13]]:
				_circle(img, p[0], p[1], 3.8, Color("1f7a3a"))
			_line(img, 12, 14, 12, 22, Color("1f5039"), 2)
		"seis_pesado":
			_ring(img, 12, 6, 3.5, Pal.GRAY_DARK)
			_poly(img, [[5, 21], [7, 9], [17, 9], [19, 21]], Pal.GRAY_DARK)
			_text(img, 11, 13, "6", Pal.WHITE)
		"tirador":
			_line(img, 12, 22, 12, 13, Pal.WOOD, 2)
			_line(img, 12, 13, 6, 4, Pal.WOOD, 2)
			_line(img, 13, 13, 18, 4, Pal.WOOD, 2)
			_line(img, 6, 5, 12, 10, Pal.MULT)
			_line(img, 18, 5, 12, 10, Pal.MULT)
			_circle(img, 12, 10, 1.5, Pal.GRAY)
		"pozo_profundo":
			_poly(img, [[3, 9], [12, 2], [21, 9]], Pal.MULT_DARK)
			_rect(img, 5, 9, 2, 7, Pal.WOOD)
			_rect(img, 17, 9, 2, 7, Pal.WOOD)
			_rect(img, 3, 15, 18, 7, Pal.GRAY)
			for bx in [5, 11, 17]:
				_rect(img, bx, 18, 1, 2, Pal.GRAY_DARK)
			_rect(img, 10, 10, 4, 4, Pal.WOOD_LIGHT)
		# ---- poco comunes
		"abuela_rosa":
			_line(img, 12, 13, 12, 23, Color("1f5039"), 2)
			_ellipse(img, 16, 17, 3, 1.5, Color("3c9a4a"))
			_circle(img, 12, 8, 6, Pal.MULT)
			_circle(img, 12, 8, 3.5, Pal.MULT_DARK)
			_circle(img, 12, 7, 1.5, Pal.MULT_LIGHT)
		"la_ultima_copa":
			_poly(img, [[3, 4], [21, 4], [12, 13]], Color("d8e8ee"))
			_poly(img, [[6, 6], [18, 6], [12, 12]], Color("f0c040"))
			_circle(img, 15, 7, 1.6, Color("3c9a4a"))
			_rect(img, 11, 13, 2, 7, Color("d8e8ee"))
			_rect(img, 7, 20, 10, 2, Color("d8e8ee"))
		"billetera_flaca":
			_rect(img, 3, 8, 18, 10, Pal.WOOD)
			_rect(img, 3, 8, 18, 3, Pal.WOOD_LIGHT)
			_rect(img, 15, 12, 6, 3, Pal.WOOD_DARK)
			_circle(img, 18, 6, 3, Pal.GOLD)
		"manos_rapidas":
			_poly(img, [[13, 1], [5, 13], [11, 13], [8, 23], [19, 9], [13, 9], [16, 1]], Pal.GOLD)
		"bolsillo":
			_poly(img, [[4, 5], [20, 5], [20, 16], [12, 22], [4, 16]], Color("2f5f9e"))
			_line(img, 5, 9, 19, 9, Color("8fb7e8"))
			_domino(img, 10, 1, 6, 6)
		"coleccionista":
			_domino(img, 3, 7, 3, 3)
			_circle(img, 15, 9, 6, Color("bfe6f2"))
			_ring(img, 15, 9, 6, Pal.GRAY)
			_line(img, 19, 14, 22, 21, Pal.WOOD, 2)
		"hormiga":
			_circle(img, 6, 13, 2.5, Pal.CHARCOAL.lightened(0.15))
			_circle(img, 12, 13, 2, Pal.CHARCOAL.lightened(0.15))
			_circle(img, 18, 13, 3.5, Pal.CHARCOAL.lightened(0.15))
			for lx in [10, 12, 14]:
				_line(img, lx, 14, lx - 3, 20, Pal.CHARCOAL.lightened(0.15))
				_line(img, lx, 12, lx - 2, 7, Pal.CHARCOAL.lightened(0.15))
			_line(img, 5, 11, 2, 6, Pal.CHARCOAL.lightened(0.15))
			_px(img, 18, 12, Pal.MULT)
		"ahorrista":
			_ellipse(img, 12, 13, 9, 6, Color("f08aa8"))
			_poly(img, [[7, 9], [9, 4], [11, 8]], Color("f08aa8"))
			_ellipse(img, 21, 13, 2, 2.5, Color("d06a88"))
			for lx in [6, 15]:
				_rect(img, lx, 18, 3, 4, Color("d06a88"))
			_rect(img, 10, 7, 5, 1, Pal.INK)
			_px(img, 17, 11, Pal.INK)
		"el_baston":
			_line(img, 8, 22, 15, 6, Pal.WOOD, 2)
			_ring(img, 12, 5, 3.5, Pal.WOOD)
			_rect(img, 7, 21, 3, 2, Pal.GOLD)
		# ---- raros
		"el_escalador":
			_line(img, 6, 2, 6, 22, Pal.WOOD_LIGHT, 2)
			_line(img, 17, 2, 17, 22, Pal.WOOD_LIGHT, 2)
			for ry in [5, 10, 15, 20]:
				_rect(img, 7, ry, 10, 1, Pal.WOOD)
		"el_espejo":
			_ellipse(img, 12, 9, 7, 8, Pal.GOLD)
			_ellipse(img, 12, 9, 5, 6, Color("bfe6f2"))
			_line(img, 9, 6, 11, 4, Pal.WHITE)
			_rect(img, 11, 17, 3, 6, Pal.GOLD)
		"doble_o_nada":
			_domino(img, 3, 4, 6, 6)
			_text(img, 14, 8, "x", Pal.MULT_LIGHT)
			_text(img, 18, 8, "2", Pal.MULT_LIGHT)
		"martillo":
			_line(img, 6, 21, 15, 9, Pal.WOOD, 2)
			_poly(img, [[9, 4], [19, 1], [22, 7], [12, 11]], Pal.GRAY)
		"eco":
			_circle(img, 6, 12, 3, Pal.NEON_PURPLE)
			for r in [6, 10, 14]:
				for y in SIZE:
					for x in range(9, SIZE):
						var d := Vector2(x - 6, y - 12).length()
						if absf(d - r) < 0.7 and absf(y - 12) < r * 0.75:
							img.set_pixel(x, y, Pal.NEON_PURPLE.lightened(0.2))
		"racha_caliente":
			_poly(img, [[12, 1], [19, 12], [18, 19], [12, 23], [6, 19], [5, 12], [9, 8], [11, 12]], Pal.ORANGE)
			_poly(img, [[12, 9], [16, 15], [15, 20], [12, 21], [9, 20], [8, 15]], Pal.GOLD)
			_ellipse(img, 12, 18, 2, 3, Pal.GOLD_LIGHT)
		"interes_compuesto":
			_rect(img, 3, 21, 18, 1, Pal.CHALK)
			for i in 4:
				_rect(img, 4 + i * 4, 17 - i * 4, 3, 4 + i * 4, Color("3c9a4a"))
			_line(img, 3, 13, 19, 3, Pal.GOLD)
			_poly(img, [[16, 2], [21, 2], [21, 7]], Pal.GOLD)
		# ---- legendarios
		"domino_de_oro":
			_domino(img, 8, 4, 6, 6, Pal.GOLD)
			for p in [[4, 4], [20, 18], [19, 5]]:
				_px(img, p[0], p[1], Pal.WHITE)
				_px(img, p[0] - 1, p[1], Pal.GOLD_LIGHT)
				_px(img, p[0] + 1, p[1], Pal.GOLD_LIGHT)
				_px(img, p[0], p[1] - 1, Pal.GOLD_LIGHT)
				_px(img, p[0], p[1] + 1, Pal.GOLD_LIGHT)
		"la_banca":
			_poly(img, [[2, 8], [12, 2], [22, 8]], Pal.GOLD)
			for cx in [4, 8, 13, 17]:
				_rect(img, cx, 9, 3, 10, Pal.IVORY)
			_rect(img, 2, 19, 20, 3, Pal.GOLD)
			_text(img, 11, 3, "$", Pal.GOLD_DARK)
		# ---- estampitas
		"oro":
			_domino(img, 8, 4, 5, 5, Pal.GOLD)
		"cristal":
			_poly(img, [[6, 8], [9, 3], [15, 3], [18, 8], [12, 21]], Color("9fd8ea"))
			_poly(img, [[9, 8], [12, 3], [15, 8], [12, 19]], Color("d8f4fb"))
		"fuego":
			_poly(img, [[12, 2], [18, 12], [17, 19], [12, 22], [7, 19], [6, 12], [10, 9], [11, 13]], Pal.MULT)
			_poly(img, [[12, 10], [15, 15], [14, 20], [10, 20], [9, 15]], Pal.ORANGE)
		"piedra":
			_poly(img, [[4, 18], [6, 9], [11, 5], [18, 7], [21, 15], [17, 21], [8, 21]], Pal.GRAY)
			_px(img, 10, 12, Pal.GRAY_DARK)
			_px(img, 15, 15, Pal.GRAY_DARK)
			_px(img, 13, 9, Pal.GRAY_DARK)
		"gemelo":
			_domino(img, 4, 3, 2, 4)
			_domino(img, 12, 7, 2, 4)
		"tijera":
			_line(img, 6, 3, 15, 15, Pal.GRAY_LIGHT, 2)
			_line(img, 18, 3, 9, 15, Pal.GRAY_LIGHT, 2)
			_ring(img, 7, 19, 3, Pal.MULT)
			_ring(img, 17, 19, 3, Pal.MULT)
		"suma":
			_text(img, 1, 7, "+", Pal.CHIPS, 2)
			_text(img, 11, 7, "1", Pal.CHIPS, 2)
		"espejo":
			_domino(img, 3, 4, 3, 3)
			_rect(img, 12, 2, 1, 20, Color("bfe6f2"))
			_domino(img, 14, 4, 3, 3)
		"fortuna":
			_ellipse(img, 12, 15, 8, 7, Color("a8854a"))
			_rect(img, 9, 5, 6, 4, Color("a8854a"))
			_rect(img, 8, 8, 8, 1, Pal.WOOD_DARK)
			_text(img, 11, 13, "$", Pal.GOLD_LIGHT)
		"tiza":
			_line(img, 5, 18, 17, 6, Pal.CHALK, 3)
			for p in [[4, 21], [7, 22], [3, 23], [9, 21]]:
				_px(img, p[0], p[1], Pal.CHALK_DIM)
		# ---- sobres
		"sobre_fichas", "sobre_estampitas", "sobre_tizas":
			var col: Color = {"sobre_fichas": Color("7a2230"), "sobre_estampitas": Pal.GOLD_DARK,
					"sobre_tizas": Pal.CHIPS_DARK}[id]
			_rect(img, 3, 5, 18, 15, col)
			_poly(img, [[3, 5], [12, 13], [21, 5]], col.lightened(0.25))
			_circle(img, 12, 12, 2.5, Pal.MULT)
		# ---- rivales y capos
		"parroquiano":
			_face(img)
			_rect(img, 5, 3, 14, 4, Color("3a4a6b"))
			_rect(img, 3, 6, 9, 2, Color("3a4a6b"))
			_mouth(img)
		"veterano":
			_face(img, Pal.GRAY_LIGHT)
			_rect(img, 8, 17, 8, 2, Pal.GRAY_LIGHT)
			_rect(img, 6, 4, 12, 3, Color("6b3d26"))
			_mouth(img)
		"el_mudo":
			_face(img)
			_hat(img, Pal.CHARCOAL, Pal.MULT_DARK)
			_rect(img, 9, 16, 6, 1, Pal.GRAY)
			for x in [9, 11, 13]:
				_px(img, x, 15, Pal.GRAY)
				_px(img, x + 1, 17, Pal.GRAY)
		"la_viuda":
			_ellipse(img, 12, 11, 8, 9, Pal.CHARCOAL)
			_face(img, Pal.CHARCOAL)
			_rect(img, 6, 6, 12, 5, Color(0.1, 0.1, 0.12, 1))
			_mouth(img, Pal.MULT_DARK)
		"el_manco":
			_face(img)
			_hat(img, Color("4a3a2a"), Color("2a1a12"))
			_mouth(img)
			_rect(img, 17, 18, 5, 4, Pal.IVORY)
		"el_tuerto":
			_face(img)
			_hat(img, Pal.MULT_DARK, Pal.INK)
			_rect(img, 13, 11, 3, 3, Pal.INK)
			_line(img, 7, 9, 16, 12, Pal.INK)
			_mouth(img)
		"el_avaro":
			_face(img, Pal.GRAY)
			_rect(img, 8, 15, 8, 1, Pal.INK)
			_circle(img, 19, 19, 4, Color("a8854a"))
			_text(img, 18, 17, "$", Pal.GOLD_LIGHT)
		"el_tahur":
			_face(img)
			_rect(img, 5, 6, 14, 2, Color("3c9a4a"))
			_mouth(img)
			_rect(img, 1, 15, 6, 8, Pal.IVORY)
			_px(img, 3, 18, Pal.MULT)
		"la_sombra":
			_ellipse(img, 12, 12, 7, 8, Color("1a1622"))
			_rect(img, 6, 20, 12, 4, Color("1a1622"))
			_px(img, 9, 11, Pal.NEON_PINK)
			_px(img, 14, 11, Pal.NEON_PINK)
		"el_cobrador":
			_face(img)
			_rect(img, 8, 2, 8, 5, Pal.INK.lightened(0.1))
			_rect(img, 5, 6, 14, 1, Pal.INK.lightened(0.1))
			_rect(img, 8, 15, 8, 2, Pal.WOOD_DARK)
		"el_rencoroso":
			_face(img, Pal.WOOD_BLACK)
			_line(img, 8, 10, 10, 11, Pal.INK)
			_line(img, 13, 11, 15, 10, Pal.INK)
			_rect(img, 10, 16, 4, 1, Pal.MULT_DARK)
			_px(img, 9, 17, Pal.MULT_DARK)
			_px(img, 14, 17, Pal.MULT_DARK)
		_:
			return false
	return true


static func rival_icon_id(run: RunState) -> String:
	if run.is_capo_round():
		return run.capo_ids[run.mesa - 1]
	return "parroquiano" if run.rival == 0 else "veterano"
