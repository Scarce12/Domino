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
	"+": ["...", ".#.", "###", ".#.", "..."], "-": ["...", "...", "###", "...", "..."],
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
			var ant := Color("8a3a22")
			# hoja que carga
			_poly(img, [[3, 9], [9, 2], [15, 4], [9, 10]], Color("5aa24a"))
			_line(img, 5, 8, 13, 4, Color("3c7a32"))
			_line(img, 9, 10, 9, 12, ant)
			# patas
			_line(img, 10, 15, 8, 18, ant)
			_line(img, 8, 18, 6, 21, ant)
			_line(img, 11, 15, 11, 21, ant)
			_line(img, 12, 15, 14, 18, ant)
			_line(img, 14, 18, 16, 21, ant)
			# cuerpo: cabeza, tórax, abdomen
			_circle(img, 6, 13, 2.6, ant)
			_ellipse(img, 11, 14, 2.2, 1.6, ant)
			_ellipse(img, 18, 14, 4.2, 3.2, ant.darkened(0.1))
			_px(img, 17, 12, ant.lightened(0.4))
			_px(img, 18, 12, ant.lightened(0.4))
			_px(img, 5, 12, Pal.INK)
			# antenas
			_line(img, 5, 11, 3, 7, ant)
			_line(img, 3, 7, 1, 8, ant)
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
			return _draw2(id, img)
	return true


static func rival_icon_id(run: RunState) -> String:
	if run.is_capo_round():
		return run.capo_ids[run.mesa - 1]
	return "parroquiano" if run.rival == 0 else "veterano"


const CLEAR := Color(0, 0, 0, 0)


## Segunda tanda de dibujos (contenido de la fase 3).
static func _draw2(id: String, img: Image) -> bool:
	match id:
		# ---- amuletos comunes
		"el_uno":
			_circle(img, 12, 12, 9.5, Pal.IVORY)
			_ring(img, 12, 12, 9, Pal.CHIPS)
			_text(img, 8, 5, "1", Pal.CHIPS_DARK, 3)
		"tres_reyes":
			var g := Pal.GOLD
			_rect(img, 4, 13, 16, 6, g)
			_poly(img, [[4, 14], [4, 6], [9, 12]], g)
			_poly(img, [[8, 13], [12, 4], [16, 13]], g)
			_poly(img, [[15, 12], [20, 6], [20, 14]], g)
			_rect(img, 4, 16, 16, 1, Pal.GOLD_DARK)
			for x in [7, 12, 17]:
				_px(img, x, 17, Pal.MULT)
			_px(img, 4, 6, Pal.CHIPS_LIGHT)
			_px(img, 12, 4, Pal.MULT_LIGHT)
			_px(img, 20, 6, Pal.CHIPS_LIGHT)
		"cuatro_vientos":
			var a := Pal.NEON_PURPLE
			var b := Pal.NEON_PURPLE.lightened(0.35)
			_poly(img, [[12, 1], [14.5, 12], [9.5, 12]], b)
			_poly(img, [[12, 23], [9.5, 12], [14.5, 12]], a)
			_poly(img, [[23, 12], [12, 9.5], [12, 14.5]], a)
			_poly(img, [[1, 12], [12, 14.5], [12, 9.5]], b)
			_circle(img, 12, 12, 1.6, Pal.GOLD)
		"la_escoba":
			_line(img, 4, 3, 14, 14, Pal.WOOD_LIGHT, 2)
			_poly(img, [[12, 13], [21, 16], [18, 23], [9, 19]], Color("d8b04a"))
			for i in 3:
				_line(img, 12 + i * 2, 17 + i, 13 + i * 2, 21, Color("a88430"))
			_line(img, 11, 15, 15, 12, Pal.MULT_DARK, 2)
		"medialuna":
			var c := Color("d8913a")
			_ellipse(img, 12, 14, 9, 6, c)
			_circle(img, 3, 17, 2.5, c.darkened(0.1))
			_circle(img, 21, 17, 2.5, c.darkened(0.1))
			for x in [8, 12, 16]:
				_line(img, x, 9, x + 1, 19, c.darkened(0.25))
			_line(img, 6, 10, 18, 10, c.lightened(0.25))
		"cortado":
			_rect(img, 7, 5, 10, 16, Color("cfe6ec"))
			_rect(img, 8, 13, 8, 7, Color("6b3d26"))
			_rect(img, 8, 9, 8, 4, Pal.IVORY)
			_rect(img, 8, 6, 8, 3, Color("cfe6ec"))
			_rect(img, 3, 21, 18, 2, Pal.IVORY_SHADE)
		"cenicero":
			_ellipse(img, 12, 16, 10, 5, Pal.GRAY)
			_ellipse(img, 12, 15, 7, 3, Pal.CHARCOAL)
			_line(img, 9, 14, 20, 9, Pal.WHITE, 2)
			_px(img, 21, 9, Pal.ORANGE)
			_px(img, 20, 8, Pal.GRAY_LIGHT)
			for p in [[19, 6], [20, 4], [18, 2]]:
				_px(img, p[0], p[1], Color(Pal.GRAY_LIGHT, 0.8))
		"farol":
			_ring(img, 12, 3, 2, Pal.CHARCOAL)
			_poly(img, [[6, 9], [12, 4], [18, 9]], Pal.CHARCOAL)
			_rect(img, 7, 9, 10, 10, Pal.GOLD_LIGHT)
			_rect(img, 7, 9, 1, 10, Pal.CHARCOAL)
			_rect(img, 16, 9, 1, 10, Pal.CHARCOAL)
			_ellipse(img, 12, 14, 2, 3, Pal.ORANGE)
			_px(img, 12, 13, Pal.WHITE)
			_rect(img, 6, 19, 12, 2, Pal.CHARCOAL)
		"la_radio":
			_line(img, 15, 8, 20, 2, Pal.GRAY_LIGHT)
			_rect(img, 2, 8, 20, 13, Pal.WOOD)
			_circle(img, 8, 14, 4, Pal.WOOD_DARK)
			for p in [[7, 13], [9, 13], [8, 15], [6, 15], [10, 15]]:
				_px(img, p[0], p[1], Pal.WOOD_LIGHT)
			_rect(img, 14, 11, 6, 3, Pal.GOLD_LIGHT)
			_px(img, 16, 12, Pal.MULT)
			_circle(img, 15, 17, 1.2, Pal.IVORY)
			_circle(img, 19, 17, 1.2, Pal.IVORY)
		"luna_sola":
			_circle(img, 11, 12, 9, Pal.GOLD_LIGHT)
			_circle(img, 15, 9, 8, CLEAR)
			_px(img, 19, 17, Pal.WHITE)
			_px(img, 21, 4, Pal.WHITE)
			_px(img, 16, 21, Pal.GOLD_LIGHT)
		"mosqueteros":
			for x in [5, 11, 17]:
				_rect(img, x, 2, 2, 14, Pal.GRAY_LIGHT)
				_px(img, x, 2, CLEAR)
				_rect(img, x - 2, 15, 6, 2, Pal.GOLD)
				_rect(img, x, 17, 2, 4, Pal.WOOD)
				_px(img, x, 21, Pal.GOLD)
		"la_chancha":
			_domino(img, 6, 3, 6, 6)
			_ellipse(img, 17, 18, 5, 4, Color("f08aa8"))
			_ellipse(img, 17, 18, 2.5, 1.8, Color("d06a88"))
			_px(img, 16, 18, Pal.INK)
			_px(img, 18, 18, Pal.INK)
		"propina":
			_ellipse(img, 12, 18, 10, 3, Pal.IVORY)
			_ellipse(img, 12, 18, 6, 1.5, Pal.IVORY_SHADE)
			_circle(img, 12, 10, 6.5, Pal.GOLD)
			_ring(img, 12, 10, 5, Pal.GOLD_DARK)
			_text(img, 11, 8, "$", Pal.GOLD_DARK)
		"termo":
			_rect(img, 8, 2, 8, 3, Pal.CHARCOAL)
			_rect(img, 8, 5, 8, 17, Pal.GRAY_LIGHT)
			_rect(img, 13, 5, 3, 17, Pal.GRAY)
			_rect(img, 8, 10, 8, 2, Color("3c7a5a"))
			_rect(img, 16, 8, 3, 9, Pal.CHARCOAL)
			_rect(img, 16, 10, 2, 5, CLEAR)
		"media_hora":
			_line(img, 12, 14, 12, 22, Pal.WHITE)
			_circle(img, 12, 9, 7, Pal.NEON_PINK)
			_ring(img, 12, 9, 4, Pal.WHITE)
			_ring(img, 12, 9, 2, Pal.WHITE)
		# ---- amuletos poco comunes
		"contrabandista":
			_rect(img, 9, 4, 6, 4, Pal.WOOD_DARK)
			_rect(img, 10, 5, 4, 3, CLEAR)
			_rect(img, 2, 8, 20, 13, Pal.WOOD)
			_rect(img, 6, 8, 2, 13, Pal.WOOD_DARK)
			_rect(img, 16, 8, 2, 13, Pal.WOOD_DARK)
			_rect(img, 11, 12, 2, 3, Pal.GOLD)
			_rect(img, 2, 9, 20, 1, Pal.WOOD_LIGHT)
		"bandoneon":
			_rect(img, 1, 6, 5, 13, Pal.CHARCOAL)
			_rect(img, 18, 6, 5, 13, Pal.CHARCOAL)
			for x in range(6, 18):
				_rect(img, x, 7 + (x % 2), 1, 11 - (x % 2) * 2, Pal.MULT if x % 2 == 0 else Pal.MULT_DARK)
			for p in [[3, 9], [3, 12], [3, 15], [20, 9], [20, 12], [20, 15]]:
				_px(img, p[0], p[1], Pal.IVORY)
		"reloj_de_bolsillo":
			_rect(img, 11, 2, 2, 3, Pal.GOLD)
			_circle(img, 12, 13, 8.5, Pal.GOLD)
			_circle(img, 12, 13, 6.5, Pal.IVORY)
			_line(img, 12, 13, 12, 8, Pal.INK)
			_line(img, 12, 13, 15, 15, Pal.INK)
			_px(img, 12, 13, Pal.MULT)
		"los_gemelos":
			_domino(img, 3, 4, 3, 3)
			_domino(img, 13, 4, 3, 3)
		"el_diario":
			_rect(img, 3, 4, 18, 16, Pal.IVORY)
			_rect(img, 5, 6, 14, 2, Pal.CHARCOAL)
			_rect(img, 5, 10, 6, 6, Pal.GRAY)
			for y in [10, 12, 14, 17]:
				_rect(img, 13, y, 6, 1, Pal.GRAY)
			_rect(img, 5, 17, 6, 1, Pal.GRAY)
			_rect(img, 12, 4, 1, 16, Pal.IVORY_SHADE)
		"el_sereno":
			_circle(img, 18, 5, 3, Pal.GOLD_LIGHT)
			_circle(img, 19, 4, 2.5, CLEAR)
			_ellipse(img, 10, 15, 7, 5, Pal.GRAY_LIGHT)
			_rect(img, 15, 11, 7, 4, Pal.GRAY_LIGHT)
			_circle(img, 9, 15, 2, Pal.CHARCOAL)
			_ring(img, 4, 10, 2, Pal.GOLD)
		"pajarito":
			var y := Color("f0c84a")
			_poly(img, [[6, 13], [1, 10], [2, 16]], y.darkened(0.2))
			_ellipse(img, 11, 14, 6.5, 5, y)
			_circle(img, 16, 9, 3.6, y)
			_px(img, 19, 9, Pal.ORANGE)
			_px(img, 20, 9, Pal.ORANGE)
			_px(img, 17, 8, Pal.INK)
			_ellipse(img, 10, 14, 3.5, 2, y.darkened(0.2))
			_line(img, 10, 19, 9, 22, Pal.ORANGE)
			_line(img, 13, 19, 13, 22, Pal.ORANGE)
		"paraguas":
			_circle(img, 12, 12, 10, Pal.MULT)
			_rect(img, 1, 12, 23, 12, CLEAR)
			_line(img, 12, 3, 7, 11, Pal.MULT_LIGHT)
			_line(img, 12, 3, 17, 11, Pal.MULT_LIGHT)
			_line(img, 12, 4, 12, 20, Pal.CHARCOAL)
			_px(img, 11, 21, Pal.CHARCOAL)
			_px(img, 10, 20, Pal.CHARCOAL)
		"abanico":
			for i in 6:
				var a0 := PI + i * PI / 6.0
				var a1 := a0 + PI / 6.0
				_poly(img, [[12, 19], [12 + cos(a0) * 11, 19 + sin(a0) * 11], [12 + cos(a1) * 11, 19 + sin(a1) * 11]],
						Pal.NEON_PINK if i % 2 == 0 else Pal.NEON_PURPLE)
			_circle(img, 12, 19, 2, Pal.GOLD)
		"la_pava":
			_line(img, 8, 9, 12, 5, Pal.CHARCOAL)
			_line(img, 12, 5, 16, 9, Pal.CHARCOAL)
			_ellipse(img, 11, 16, 8, 6, Pal.GRAY_LIGHT)
			_ellipse(img, 11, 10, 4, 1.5, Pal.GRAY)
			_poly(img, [[17, 15], [22, 9], [23, 11], [19, 18]], Pal.GRAY_LIGHT)
			_px(img, 22, 6, Color(Pal.WHITE, 0.8))
			_px(img, 21, 4, Color(Pal.WHITE, 0.8))
			_ellipse(img, 11, 19, 3, 1, Pal.ORANGE)
		"el_joyero":
			_ring(img, 12, 16, 6, Pal.GOLD)
			_ring(img, 12, 16, 5, Pal.GOLD_DARK)
			_poly(img, [[7, 7], [12, 2], [17, 7], [12, 12]], Pal.CHIPS_LIGHT)
			_poly(img, [[7, 7], [12, 2], [12, 7]], Pal.WHITE)
		"la_cantera":
			_ellipse(img, 7, 19, 5, 3.5, Pal.GRAY)
			_line(img, 7, 19, 17, 6, Pal.WOOD_LIGHT, 2)
			_line(img, 9, 3, 15, 5, Pal.GRAY_LIGHT, 2)
			_line(img, 15, 5, 21, 11, Pal.GRAY_LIGHT, 2)
		"prestamista":
			for i in 4:
				_ellipse(img, 12, 19 - i * 3, 7, 2.5, Pal.GOLD)
				_rect(img, 5, 19 - i * 3, 15, 1, Pal.GOLD_DARK)
			_text(img, 11, 6, "$", Pal.GOLD_DARK)
		"partitura":
			_rect(img, 3, 4, 18, 16, Pal.IVORY)
			for y in [7, 9, 11, 13, 15]:
				_rect(img, 4, y, 16, 1, Pal.GRAY_LIGHT)
			_circle(img, 8, 14, 1.6, Pal.INK)
			_line(img, 9, 14, 9, 7, Pal.INK)
			_circle(img, 14, 12, 1.6, Pal.INK)
			_line(img, 15, 12, 15, 5, Pal.INK)
			_line(img, 9, 7, 15, 5, Pal.INK)
		# ---- amuletos raros
		"la_yapa":
			_circle(img, 9, 6, 2.5, Pal.GOLD)
			_circle(img, 15, 6, 2.5, Pal.GOLD)
			_rect(img, 4, 10, 16, 12, Pal.MULT)
			_rect(img, 3, 8, 18, 3, Pal.MULT_LIGHT)
			_rect(img, 11, 8, 2, 14, Pal.GOLD)
		"la_ola":
			_poly(img, [[1, 21], [1, 15], [5, 8], [12, 4], [19, 6], [22, 11], [18, 10], [15, 11], [14, 15], [18, 21]], Pal.CHIPS)
			_line(img, 5, 9, 12, 5, Pal.CHIPS_LIGHT)
			_line(img, 12, 5, 19, 7, Pal.WHITE)
			_px(img, 21, 13, Pal.WHITE)
			_px(img, 19, 14, Pal.WHITE)
		"el_puente":
			_rect(img, 1, 9, 22, 3, Pal.GRAY_LIGHT)
			_rect(img, 3, 12, 3, 8, Pal.GRAY)
			_rect(img, 18, 12, 3, 8, Pal.GRAY)
			_ring(img, 12, 19, 6, Pal.GRAY)
			_rect(img, 1, 20, 22, 2, Pal.CHIPS)
			for x in range(2, 23, 3):
				_px(img, x, 8, Pal.GRAY_LIGHT)
		"telescopio":
			_line(img, 11, 13, 6, 22, Pal.CHARCOAL)
			_line(img, 11, 13, 11, 22, Pal.CHARCOAL)
			_line(img, 11, 13, 16, 22, Pal.CHARCOAL)
			_line(img, 4, 16, 18, 6, Pal.GOLD_DARK, 3)
			_circle(img, 19, 5, 2.5, Pal.CHIPS_LIGHT)
			_px(img, 4, 3, Pal.WHITE)
			_px(img, 8, 6, Pal.GOLD_LIGHT)
		"bola_de_nieve":
			_circle(img, 12, 13, 8.5, Pal.WHITE)
			_circle(img, 14, 15, 5, Color("dfeef5"))
			for p in [[8, 9], [15, 8], [10, 16], [17, 13]]:
				_px(img, p[0], p[1], Pal.CHIPS_LIGHT)
		"gato_negro":
			var k := Color("1a1622")
			_poly(img, [[5, 10], [5, 2], [10, 7]], k)
			_poly(img, [[19, 10], [19, 2], [14, 7]], k)
			_circle(img, 12, 13, 8, k)
			_rect(img, 8, 11, 2, 2, Pal.GOLD_LIGHT)
			_rect(img, 14, 11, 2, 2, Pal.GOLD_LIGHT)
			_px(img, 9, 11, Pal.INK)
			_px(img, 15, 11, Pal.INK)
			_px(img, 12, 15, Pal.NEON_PINK)
			for p in [[5, 15], [4, 17], [19, 15], [20, 17]]:
				_px(img, p[0], p[1], Pal.GRAY)
		"sombrero_de_copa":
			_rect(img, 7, 3, 10, 14, Pal.CHARCOAL)
			_rect(img, 7, 13, 10, 2, Pal.MULT)
			_rect(img, 3, 17, 18, 2, Pal.CHARCOAL)
			_rect(img, 8, 4, 1, 8, Pal.GRAY_DARK)
			_px(img, 20, 5, Pal.GOLD_LIGHT)
			_px(img, 21, 6, Pal.GOLD_LIGHT)
			_px(img, 3, 9, Pal.GOLD_LIGHT)
		# ---- amuletos legendarios
		"rey_de_la_mesa":
			_rect(img, 5, 7, 14, 4, Pal.GOLD)
			_poly(img, [[5, 8], [5, 2], [9, 7]], Pal.GOLD)
			_poly(img, [[8, 8], [12, 1], [16, 8]], Pal.GOLD)
			_poly(img, [[15, 7], [19, 2], [19, 8]], Pal.GOLD)
			_px(img, 12, 2, Pal.MULT_LIGHT)
			_rect(img, 3, 13, 18, 8, Pal.IVORY)
			_rect(img, 12, 14, 1, 6, Pal.IVORY_SHADE)
			for p in [[6, 15], [8, 17], [6, 19], [16, 16], [18, 18]]:
				_px(img, p[0], p[1], Pal.MULT)
		"reloj_de_arena":
			_rect(img, 5, 2, 14, 2, Pal.WOOD)
			_rect(img, 5, 20, 14, 2, Pal.WOOD)
			_poly(img, [[7, 4], [17, 4], [12, 12]], Color("cfe6ec"))
			_poly(img, [[12, 12], [6, 20], [18, 20]], Color("cfe6ec"))
			_poly(img, [[10, 7], [14, 7], [12, 11]], Pal.GOLD_LIGHT)
			_poly(img, [[12, 14], [8, 20], [16, 20]], Pal.GOLD_LIGHT)
			_rect(img, 5, 4, 1, 16, Pal.WOOD_DARK)
			_rect(img, 18, 4, 1, 16, Pal.WOOD_DARK)
		"fenix":
			_poly(img, [[12, 12], [1, 3], [4, 12], [2, 16]], Pal.ORANGE)
			_poly(img, [[12, 12], [23, 3], [20, 12], [22, 16]], Pal.ORANGE)
			_poly(img, [[12, 12], [4, 7], [7, 13]], Pal.MULT)
			_poly(img, [[12, 12], [20, 7], [17, 13]], Pal.MULT)
			_poly(img, [[9, 17], [12, 23], [15, 17]], Pal.MULT)
			_ellipse(img, 12, 14, 3, 5, Pal.GOLD)
			_circle(img, 12, 7, 2.5, Pal.GOLD_LIGHT)
			_px(img, 12, 7, Pal.INK)
			_px(img, 12, 3, Pal.ORANGE)
		"alquimista":
			_rect(img, 10, 1, 4, 2, Pal.WOOD)
			_rect(img, 10, 3, 4, 6, Color("cfe6ec"))
			_circle(img, 12, 15, 7.5, Color("cfe6ec"))
			_ellipse(img, 12, 17, 6, 4.5, Pal.NEON_PURPLE)
			_px(img, 10, 15, Pal.WHITE)
			_px(img, 14, 17, Pal.WHITE)
			_px(img, 12, 11, Pal.WHITE)
		# ---- estampitas nuevas
		"resta":
			_text(img, 1, 7, "-", Pal.MULT, 2)
			_text(img, 11, 7, "1", Pal.MULT, 2)
		"trueque":
			_line(img, 4, 8, 17, 8, Pal.CHIPS, 2)
			_poly(img, [[17, 4], [22, 8.5], [17, 13]], Pal.CHIPS)
			_line(img, 7, 16, 20, 16, Pal.MULT, 2)
			_poly(img, [[7, 12], [2, 16.5], [7, 21]], Pal.MULT)
		"doble":
			_domino(img, 8, 4, 2, 2)
			_px(img, 4, 6, Pal.GOLD_LIGHT)
			_px(img, 19, 16, Pal.GOLD_LIGHT)
		"santo":
			_ellipse(img, 12, 4, 7, 2.5, Pal.GOLD_LIGHT)
			_ellipse(img, 12, 4, 4.5, 1, CLEAR)
			_domino(img, 3, 8, 1, 5)
			_domino(img, 13, 8, 3, 4)
		"caridad":
			_circle(img, 8, 9, 4.5, Pal.MULT)
			_circle(img, 16, 9, 4.5, Pal.MULT)
			_poly(img, [[3.5, 10], [20.5, 10], [12, 21]], Pal.MULT)
			_text(img, 11, 9, "$", Pal.GOLD_LIGHT)
		"maestro":
			_poly(img, [[1, 9], [12, 4], [23, 9], [12, 14]], Pal.CHARCOAL)
			_rect(img, 7, 11, 10, 6, Pal.CHARCOAL.lightened(0.15))
			_line(img, 12, 9, 20, 10, Pal.GOLD)
			_line(img, 20, 10, 20, 17, Pal.GOLD)
			_px(img, 20, 18, Pal.GOLD_LIGHT)
		"tiempo":
			_circle(img, 12, 12, 9.5, Pal.IVORY)
			_ring(img, 12, 12, 9, Pal.CHARCOAL)
			_line(img, 12, 12, 12, 6, Pal.INK)
			_line(img, 12, 12, 16, 14, Pal.INK)
			for p in [[12, 4], [20, 12], [12, 20], [4, 12]]:
				_px(img, p[0], p[1], Pal.CHARCOAL)
			_px(img, 12, 12, Pal.MULT)
		"viento":
			_line(img, 2, 8, 15, 8, Pal.CHIPS_LIGHT, 2)
			_ring(img, 16, 5, 3, Pal.CHIPS_LIGHT)
			_line(img, 4, 14, 19, 14, Pal.CHIPS_LIGHT, 2)
			_ring(img, 19, 17, 3, Pal.CHIPS_LIGHT)
			_line(img, 2, 19, 10, 19, Pal.CHIPS_LIGHT)
			_poly(img, [[4, 2], [9, 3], [5, 6]], Color("5aa24a"))
		"rayo":
			_circle(img, 7, 9, 4, Pal.GRAY_LIGHT)
			_circle(img, 13, 6, 5, Pal.GRAY_LIGHT)
			_circle(img, 18, 9, 4, Pal.GRAY_LIGHT)
			_rect(img, 5, 9, 15, 4, Pal.GRAY_LIGHT)
			_poly(img, [[12, 12], [8, 18], [11, 18], [9, 23], [16, 15], [13, 15], [15, 12]], Pal.GOLD_LIGHT)
		"fe":
			_ellipse(img, 12, 5, 2.5, 4, Pal.ORANGE)
			_px(img, 12, 6, Pal.GOLD_LIGHT)
			_rect(img, 9, 10, 6, 11, Pal.IVORY)
			_rect(img, 13, 10, 2, 11, Pal.IVORY_SHADE)
			_rect(img, 6, 20, 12, 2, Pal.GOLD)
		"diablo":
			_poly(img, [[5, 9], [3, 1], [10, 6]], Pal.MULT_DARK)
			_poly(img, [[19, 9], [21, 1], [14, 6]], Pal.MULT_DARK)
			_circle(img, 12, 13, 8, Pal.MULT)
			_line(img, 7, 10, 10, 12, Pal.GOLD_LIGHT)
			_line(img, 17, 10, 14, 12, Pal.GOLD_LIGHT)
			_line(img, 8, 16, 16, 16, Pal.INK)
			_px(img, 8, 15, Pal.INK)
			_px(img, 16, 15, Pal.INK)
		"logro":
			_rect(img, 6, 3, 12, 9, Pal.GOLD)
			_ring(img, 5, 7, 3, Pal.GOLD)
			_ring(img, 19, 7, 3, Pal.GOLD)
			_ellipse(img, 12, 11, 6, 4, Pal.GOLD)
			_rect(img, 8, 4, 2, 7, Pal.GOLD_LIGHT)
			_rect(img, 11, 14, 2, 4, Pal.GOLD_DARK)
			_rect(img, 7, 18, 10, 3, Pal.WOOD)
			_rect(img, 9, 19, 6, 1, Pal.GOLD_LIGHT)
			_px(img, 12, 6, Pal.WHITE)
		# ---- capos nuevos
		"el_cura":
			_face(img, Pal.CHARCOAL)
			_ellipse(img, 12, 5, 5, 3, Pal.CHARCOAL)
			_rect(img, 3, 6, 18, 2, Pal.CHARCOAL)
			_mouth(img)
			_rect(img, 11, 20, 2, 2, Pal.WHITE)
		"la_bruja":
			_rect(img, 6, 8, 2, 12, Pal.CHARCOAL)
			_rect(img, 16, 8, 2, 12, Pal.CHARCOAL)
			_face(img, Pal.CHARCOAL)
			_poly(img, [[6, 7], [15, 0], [18, 7]], Pal.NEON_PURPLE)
			_rect(img, 3, 7, 18, 2, Pal.NEON_PURPLE.darkened(0.3))
			_px(img, 15, 14, Color("5aa24a"))
			_rect(img, 10, 16, 4, 1, Pal.NEON_PURPLE.darkened(0.4))
			_px(img, 13, 15, Pal.NEON_PURPLE.darkened(0.4))
		"el_borracho":
			_face(img, Pal.WOOD_LIGHT)
			_px(img, 7, 5, Pal.WOOD_LIGHT)
			_px(img, 16, 5, Pal.WOOD_LIGHT)
			_rect(img, 8, 12, 3, 1, Pal.INK)
			_rect(img, 13, 12, 3, 1, Pal.INK)
			_rect(img, 11, 13, 2, 2, Pal.MULT_LIGHT)
			_px(img, 8, 14, Color("e88a8a"))
			_px(img, 15, 14, Color("e88a8a"))
			_mouth(img)
			_rect(img, 18, 14, 3, 8, Color("3c7a32"))
			_rect(img, 19, 11, 1, 3, Color("3c7a32"))
		"el_comisario":
			_face(img)
			_rect(img, 6, 3, 12, 5, Pal.CHIPS_DARK)
			_rect(img, 6, 8, 13, 1, Pal.INK)
			_px(img, 12, 5, Pal.GOLD_LIGHT)
			_px(img, 11, 5, Pal.GOLD)
			_px(img, 13, 5, Pal.GOLD)
			_rect(img, 9, 15, 6, 1, Pal.WOOD_DARK)
			_px(img, 8, 16, Pal.WOOD_DARK)
			_px(img, 15, 16, Pal.WOOD_DARK)
		"la_duquesa":
			_ellipse(img, 12, 7, 7, 4, Color("d8b04a"))
			_face(img, Color("d8b04a"))
			_circle(img, 12, 3, 2.5, Color("d8b04a"))
			_px(img, 9, 5, Pal.GOLD_LIGHT)
			_px(img, 12, 4, Pal.CHIPS_LIGHT)
			_px(img, 15, 5, Pal.GOLD_LIGHT)
			_rect(img, 10, 16, 4, 1, Pal.MULT)
			for x in range(7, 18, 2):
				_px(img, x, 20, Pal.WHITE)
		"el_mozo":
			_face(img, Pal.INK)
			_px(img, 9, 6, Pal.GRAY)
			_rect(img, 6, 21, 12, 3, Pal.WHITE)
			_poly(img, [[8, 19], [12, 21], [8, 23]], Pal.MULT_DARK)
			_poly(img, [[16, 19], [12, 21], [16, 23]], Pal.MULT_DARK)
			_rect(img, 10, 15, 4, 1, Pal.INK)
			_mouth(img)
		"el_patron":
			_face(img)
			_hat(img, Color("2a2a2a"), Pal.IVORY)
			_mouth(img)
			_line(img, 13, 16, 20, 15, Pal.WOOD, 1)
			_px(img, 21, 15, Pal.ORANGE)
			_px(img, 21, 12, Pal.GRAY_LIGHT)
			_px(img, 20, 10, Pal.GRAY_LIGHT)
			_px(img, 11, 16, Pal.GOLD_LIGHT)
		_:
			return _draw3(id, img)
	return true


## Fase 7: amuletos nuevos.
static func _draw3(id: String, img: Image) -> bool:
	match id:
		"la_picada":
			_ellipse(img, 12, 16, 10, 5, Pal.WOOD_LIGHT)
			_ellipse(img, 12, 15, 9, 4, Pal.WOOD_SHINE)
			_rect(img, 5, 11, 5, 4, Color("f2d36b"))
			_circle(img, 13, 13, 2.5, Color("c0392b"))
			_px(img, 12, 12, Color("f3c1b5"))
			_rect(img, 16, 12, 4, 3, Color("e9c46a"))
			_circle(img, 9, 16, 1.5, Color("4a7a2a"))
		"fernet":
			_rect(img, 7, 5, 10, 17, Color("3a1a0e"))
			_rect(img, 8, 6, 8, 5, Color("e8d9c0"))
			_rect(img, 8, 11, 8, 10, Color("5a2a14"))
			_rect(img, 9, 7, 2, 12, Color(1, 1, 1, 0.25))
			for x in [9, 12, 14]:
				_px(img, x, 8, Pal.WHITE)
			_rect(img, 6, 22, 12, 1, Pal.GRAY_LIGHT)
		"el_cero":
			_ring(img, 12, 12, 9, Pal.CHALK)
			_ring(img, 12, 12, 8, Pal.CHALK)
			_line(img, 6, 18, 18, 6, Pal.MULT, 2)
		"dos_por_dos":
			_domino(img, 3, 4, 2, 2)
			_domino(img, 13, 5, 2, 2)
			_text(img, 9, 19, "x", Pal.GOLD)
		"el_impar":
			_domino(img, 8, 4, 2, 1)
			_text(img, 2, 2, "1", Pal.MULT_LIGHT)
			_text(img, 18, 17, "3", Pal.MULT_LIGHT)
		"el_par":
			_domino(img, 8, 4, 3, 3)
			_text(img, 2, 2, "2", Pal.CHIPS_LIGHT)
			_text(img, 18, 17, "4", Pal.CHIPS_LIGHT)
		"la_birome":
			_line(img, 4, 20, 18, 4, Color("2f5fd6"), 3)
			_line(img, 16, 6, 19, 3, Pal.WHITE, 2)
			_line(img, 3, 21, 5, 19, Pal.INK, 1)
			_px(img, 2, 22, Color("1a3a8a"))
		"el_sifon":
			_rect(img, 7, 8, 10, 14, Color("7fd4e6"))
			_rect(img, 8, 9, 3, 12, Color(1, 1, 1, 0.45))
			_rect(img, 9, 3, 6, 5, Pal.GRAY_LIGHT)
			_rect(img, 15, 4, 5, 2, Pal.GRAY)
			_px(img, 21, 6, Color("7fd4e6"))
			_px(img, 21, 8, Color("7fd4e6"))
		"la_grandota":
			_domino(img, 8, 4, 6, 5)
			_rect(img, 3, 3, 2, 5, Pal.GOLD)
			_rect(img, 2, 4, 4, 1, Pal.GOLD)
			_rect(img, 19, 16, 2, 5, Pal.GOLD)
			_rect(img, 18, 18, 4, 1, Pal.GOLD)
		"la_chiquita":
			_domino(img, 8, 6, 1, 2)
			_circle(img, 5, 5, 2, Pal.NEON_PINK)
			_circle(img, 19, 5, 2, Pal.NEON_PINK)
			_px(img, 5, 5, Pal.WHITE)
		"el_madrugador":
			_circle(img, 12, 17, 7, Color("f7b733"))
			_rect(img, 2, 17, 20, 6, Pal.FELT_DARK)
			for a in [[12, 3, 12, 7], [4, 9, 7, 11], [20, 9, 17, 11]]:
				_line(img, a[0], a[1], a[2], a[3], Pal.GOLD_LIGHT)
			_rect(img, 2, 17, 20, 1, Pal.GOLD)
		"el_trasnochado":
			_circle(img, 12, 12, 9, Color("2a2a5a"))
			_circle(img, 15, 9, 6, Color("2a2a5a").darkened(0.6))
			_circle(img, 9, 12, 5, Color("f3e6a8"))
			_circle(img, 11, 10, 4, Color("2a2a5a"))
			_px(img, 17, 16, Pal.WHITE)
			_px(img, 19, 6, Pal.WHITE)
		"la_libreta":
			_rect(img, 5, 3, 14, 19, Color("e8d9b0"))
			_rect(img, 5, 3, 3, 19, Color("b5432f"))
			for y in [7, 10, 13, 16]:
				_rect(img, 9, y, 8, 1, Color("6a8aa8"))
			_text(img, 10, 6, "4", Pal.INK)
		"la_propina":
			_ellipse(img, 12, 17, 9, 4, Pal.GOLD_DARK)
			_ellipse(img, 12, 16, 8, 3, Pal.GOLD)
			_circle(img, 12, 10, 5, Pal.GOLD)
			_ring(img, 12, 10, 5, Pal.GOLD_DARK)
			_text(img, 11, 8, "$", Pal.GOLD_DARK)
		"el_espejito":
			_ellipse(img, 12, 10, 7, 8, Pal.GOLD)
			_ellipse(img, 12, 10, 5, 6, Color("bfe6f2"))
			_line(img, 9, 8, 12, 5, Pal.WHITE)
			_rect(img, 11, 18, 2, 5, Pal.GOLD_DARK)
		"el_siete":
			_rect(img, 4, 4, 16, 16, Pal.MULT)
			_text(img, 9, 6, "7", Pal.GOLD_LIGHT, 2)
			_rect(img, 4, 4, 16, 1, Pal.MULT_LIGHT)
		"la_balanza":
			_rect(img, 11, 4, 2, 16, Pal.GOLD_DARK)
			_rect(img, 3, 6, 18, 1, Pal.GOLD)
			_ellipse(img, 6, 13, 4, 2, Pal.GOLD)
			_ellipse(img, 18, 13, 4, 2, Pal.GOLD)
			_line(img, 3, 7, 4, 12, Pal.GOLD_DARK)
			_line(img, 21, 7, 20, 12, Pal.GOLD_DARK)
			_rect(img, 7, 20, 10, 2, Pal.GOLD)
		"el_arquitecto":
			_rect(img, 3, 19, 18, 3, Pal.WOOD)
			for i in 4:
				_rect(img, 4 + i * 4, 15 - i * 3, 4, 4 + i * 3, [Pal.IVORY, Pal.IVORY_SHADE][i % 2])
			_line(img, 3, 3, 20, 3, Pal.GOLD, 1)
			_line(img, 3, 3, 3, 8, Pal.GOLD, 1)
		"el_cartero":
			_rect(img, 3, 7, 18, 12, Pal.IVORY)
			_poly(img, [[3, 7], [12, 14], [21, 7]], Pal.IVORY_SHADE)
			_circle(img, 12, 13, 2, Pal.MULT)
			_rect(img, 16, 9, 3, 3, Pal.CHIPS)
		"el_recaudador":
			_rect(img, 5, 6, 14, 14, Color("5a3a22"))
			_rect(img, 5, 6, 14, 3, Color("7a5232"))
			_rect(img, 10, 2, 4, 5, Color("5a3a22"))
			_text(img, 9, 11, "$", Pal.GOLD_LIGHT)
		"el_equilibrista":
			_line(img, 2, 15, 21, 15, Pal.GRAY_LIGHT)
			_circle(img, 12, 8, 2.5, SKIN)
			_rect(img, 11, 10, 2, 5, Pal.MULT)
			_line(img, 6, 11, 18, 11, Pal.WOOD_LIGHT)
			_text(img, 3, 17, "3", Pal.CHIPS_LIGHT)
			_text(img, 17, 17, "4", Pal.CHIPS_LIGHT)
		"la_brujula":
			_circle(img, 12, 12, 9, Pal.GOLD)
			_circle(img, 12, 12, 7.5, Pal.IVORY)
			_poly(img, [[4, 12], [12, 10], [12, 14]], Pal.MULT)
			_poly(img, [[20, 12], [12, 10], [12, 14]], Pal.GRAY)
			_px(img, 12, 12, Pal.INK)
		"el_carpintero":
			_line(img, 5, 19, 15, 9, Pal.WOOD_LIGHT, 2)
			_rect(img, 13, 4, 8, 6, Pal.GRAY_LIGHT)
			_rect(img, 13, 4, 8, 2, Pal.WHITE)
			_domino(img, 2, 3, 4, 4)
		"cartas_marcadas":
			_rect(img, 3, 5, 11, 15, Pal.IVORY)
			_rect(img, 10, 3, 11, 15, Pal.WHITE)
			_text(img, 13, 7, "5", Pal.MULT)
			_px(img, 19, 4, Pal.MULT)
			_px(img, 18, 5, Pal.MULT)
			_px(img, 4, 18, Pal.MULT)
		"las_mellizas":
			_circle(img, 7, 9, 4, SKIN)
			_circle(img, 17, 9, 4, SKIN)
			_rect(img, 3, 5, 8, 2, Pal.GOLD)
			_rect(img, 13, 5, 8, 2, Pal.GOLD)
			_rect(img, 4, 14, 6, 8, Pal.NEON_PINK)
			_rect(img, 14, 14, 6, 8, Pal.NEON_PINK)
			_px(img, 6, 9, Pal.INK)
			_px(img, 16, 9, Pal.INK)
		"el_metronomo":
			_poly(img, [[6, 22], [10, 2], [14, 2], [18, 22]], Pal.WOOD)
			_poly(img, [[8, 20], [11, 5], [13, 5], [16, 20]], Pal.WOOD_LIGHT)
			_line(img, 12, 19, 17, 5, Pal.GOLD, 1)
			_rect(img, 15, 9, 3, 2, Pal.GOLD_LIGHT)
		"el_pulpo":
			_ellipse(img, 12, 8, 7, 6, Color("c0507a"))
			for x in [5, 9, 13, 17]:
				_line(img, x + 1, 13, x, 21, Color("a03a62"), 2)
			_px(img, 9, 8, Pal.WHITE)
			_px(img, 15, 8, Pal.WHITE)
			_px(img, 9, 9, Pal.INK)
			_px(img, 15, 9, Pal.INK)
		"el_buzo":
			_circle(img, 12, 11, 8, Pal.GOLD_DARK)
			_circle(img, 12, 11, 5, Color("6fc3d8"))
			_line(img, 9, 9, 11, 7, Pal.WHITE)
			_rect(img, 6, 19, 12, 3, Pal.GOLD_DARK)
			_circle(img, 20, 4, 1.5, Color("bfe6f2"))
			_circle(img, 21, 8, 1, Color("bfe6f2"))
		"el_cazador":
			_ring(img, 12, 12, 8, Pal.MULT)
			_ring(img, 12, 12, 4, Pal.MULT)
			_line(img, 12, 2, 12, 22, Pal.INK)
			_line(img, 2, 12, 22, 12, Pal.INK)
			_px(img, 12, 12, Pal.GOLD_LIGHT)
		"el_relojero":
			_circle(img, 12, 13, 8, Pal.GOLD)
			_circle(img, 12, 13, 6.5, Pal.IVORY)
			_line(img, 12, 13, 12, 8, Pal.INK)
			_line(img, 12, 13, 16, 15, Pal.INK)
			_rect(img, 10, 2, 4, 3, Pal.GOLD_DARK)
			_circle(img, 19, 6, 2, Pal.GRAY_LIGHT)
		"el_sastre":
			_line(img, 4, 20, 20, 4, Pal.GRAY_LIGHT, 2)
			_ring(img, 18, 6, 2, Pal.GRAY_LIGHT)
			_line(img, 6, 6, 19, 19, Color("bfe6f2"), 1)
			_poly(img, [[3, 16], [8, 21], [3, 21]], Color("bfe6f2"))
		"el_herrero":
			_rect(img, 4, 15, 16, 4, Pal.GRAY_DARK)
			_rect(img, 7, 19, 10, 3, Pal.GRAY_DARK)
			_rect(img, 2, 15, 4, 2, Pal.GRAY_DARK)
			_rect(img, 10, 4, 10, 5, Pal.GRAY)
			_line(img, 8, 13, 15, 8, Pal.WOOD_LIGHT, 2)
			_px(img, 4, 12, Pal.ORANGE)
			_px(img, 6, 11, Pal.GOLD_LIGHT)
		"la_vidente":
			_ellipse(img, 12, 19, 8, 3, Pal.WOOD)
			_circle(img, 12, 11, 7, Color("8a6ad8"))
			_circle(img, 12, 11, 4, Color("c4b0ff"))
			_px(img, 10, 8, Pal.WHITE)
			_px(img, 11, 8, Pal.WHITE)
			_px(img, 15, 13, Color("e9e0ff"))
		"el_domador":
			_line(img, 4, 20, 10, 8, Pal.WOOD, 2)
			_line(img, 10, 8, 20, 4, Pal.MULT_DARK, 1)
			_line(img, 20, 4, 21, 12, Pal.MULT_DARK, 1)
			_rect(img, 13, 14, 8, 8, Pal.GOLD)
			_poly(img, [[13, 14], [15, 11], [17, 14], [19, 11], [21, 14]], Pal.GOLD)
		"a_todo_o_nada":
			_rect(img, 4, 4, 7, 7, Pal.WHITE)
			_rect(img, 13, 13, 7, 7, Pal.WHITE)
			_px(img, 7, 7, Pal.INK)
			for p in [[14, 14], [18, 14], [16, 16], [14, 18], [18, 18]]:
				_px(img, p[0], p[1], Pal.INK)
			_text(img, 14, 3, "0", Pal.MULT_LIGHT)
		"el_mago":
			_poly(img, [[6, 14], [12, 1], [18, 14]], Color("3a2a8a"))
			_rect(img, 3, 14, 18, 3, Color("3a2a8a"))
			_px(img, 11, 7, Pal.GOLD_LIGHT)
			_px(img, 14, 10, Pal.GOLD_LIGHT)
			_poly(img, [[8, 23], [10, 18], [12, 21], [14, 17], [16, 23]], Pal.ORANGE)
			_px(img, 12, 22, Pal.GOLD_LIGHT)
		"el_rey_de_copas":
			_poly(img, [[6, 4], [18, 4], [16, 12], [8, 12]], Pal.GOLD)
			_rect(img, 11, 12, 2, 6, Pal.GOLD_DARK)
			_rect(img, 7, 18, 10, 3, Pal.GOLD)
			_rect(img, 7, 5, 10, 2, Pal.MULT)
			_px(img, 9, 8, Pal.GOLD_LIGHT)
			_poly(img, [[8, 2], [10, 0], [12, 2], [14, 0], [16, 2]], Pal.GOLD_LIGHT)
		"la_reina_de_espadas":
			_line(img, 12, 2, 12, 17, Pal.GRAY_LIGHT, 2)
			_rect(img, 7, 16, 10, 2, Pal.GOLD)
			_rect(img, 11, 18, 2, 4, Pal.WOOD)
			_poly(img, [[5, 6], [8, 2], [10, 5], [12, 1], [14, 5], [16, 2], [19, 6]], Pal.GOLD)
			_px(img, 12, 3, Pal.MULT)
		"el_diablo":
			_circle(img, 12, 13, 8, Pal.MULT)
			_poly(img, [[4, 9], [5, 1], [9, 7]], Pal.MULT_DARK)
			_poly(img, [[20, 9], [19, 1], [15, 7]], Pal.MULT_DARK)
			_rect(img, 8, 11, 3, 2, Pal.GOLD_LIGHT)
			_rect(img, 14, 11, 3, 2, Pal.GOLD_LIGHT)
			_line(img, 8, 17, 16, 17, Pal.INK)
			_px(img, 9, 16, Pal.INK)
			_px(img, 15, 16, Pal.INK)
		"la_virgen":
			_ring(img, 12, 7, 6, Pal.GOLD_LIGHT)
			_circle(img, 12, 8, 3.5, SKIN)
			_poly(img, [[12, 5], [5, 22], [19, 22]], Color("4a7ad8"))
			_poly(img, [[12, 9], [9, 22], [15, 22]], Pal.WHITE)
			_rect(img, 10, 5, 4, 1, Color("4a7ad8"))
		# ---- estampitas nuevas
		"estrella":
			_poly(img, [[12, 2], [15, 9], [22, 9], [16.5, 14], [19, 22], [12, 17], [5, 22], [7.5, 14], [2, 9], [9, 9]], Pal.GOLD)
			_poly(img, [[12, 6], [13.5, 10], [10.5, 10]], Pal.GOLD_LIGHT)
		"rueda":
			_ring(img, 12, 12, 9, Pal.WOOD_LIGHT)
			_ring(img, 12, 12, 8, Pal.WOOD)
			for d in [[12, 3, 12, 21], [3, 12, 21, 12], [6, 6, 18, 18], [18, 6, 6, 18]]:
				_line(img, d[0], d[1], d[2], d[3], Pal.WOOD_LIGHT)
			_circle(img, 12, 12, 2, Pal.GOLD)
		"torre":
			_rect(img, 7, 6, 10, 16, Pal.GRAY)
			for x in [7, 11, 15]:
				_rect(img, x, 3, 2, 3, Pal.GRAY)
			_rect(img, 10, 15, 4, 7, Pal.INK)
			_poly(img, [[14, 1], [11, 7], [14, 7], [12, 12], [18, 5], [15, 5], [17, 1]], Pal.GOLD_LIGHT)
		"ermitano":
			_poly(img, [[12, 2], [5, 22], [19, 22]], Color("6a5a8a"))
			_circle(img, 12, 7, 2.5, SKIN)
			_line(img, 19, 6, 19, 22, Pal.WOOD_LIGHT)
			_circle(img, 19, 5, 2, Pal.GOLD_LIGHT)
		"templanza":
			_poly(img, [[4, 10], [10, 10], [9, 20], [5, 20]], Color("bfe6f2"))
			_poly(img, [[14, 4], [20, 4], [19, 14], [15, 14]], Color("bfe6f2"))
			_line(img, 10, 12, 15, 8, Color("4a9ad8"), 2)
			_rect(img, 5, 16, 4, 4, Color("4a9ad8"))
		"mundo":
			_circle(img, 12, 12, 9, Color("3a7ad8"))
			_poly(img, [[6, 7], [11, 5], [12, 10], [8, 13]], Color("4aa85a"))
			_poly(img, [[13, 13], [18, 12], [17, 18], [13, 19]], Color("4aa85a"))
			_ring(img, 12, 12, 10.5, Pal.GOLD)
		"sol":
			_circle(img, 12, 12, 6, Pal.GOLD)
			for d in [[12, 1, 12, 4], [12, 20, 12, 23], [1, 12, 4, 12], [20, 12, 23, 12], [4, 4, 6, 6], [20, 4, 18, 6], [4, 20, 6, 18], [20, 20, 18, 18]]:
				_line(img, d[0], d[1], d[2], d[3], Pal.ORANGE)
			_px(img, 10, 11, Pal.WOOD)
			_px(img, 14, 11, Pal.WOOD)
		"luna":
			_circle(img, 12, 12, 9, Color("e8e2c0"))
			_circle(img, 16, 9, 7, Color(0, 0, 0, 0))
			_px(img, 8, 14, Color("b8b090"))
			_px(img, 7, 9, Color("b8b090"))
			_px(img, 20, 18, Pal.WHITE)
		"carro":
			_rect(img, 4, 8, 16, 8, Pal.MULT)
			_rect(img, 4, 8, 16, 2, Pal.MULT_LIGHT)
			_circle(img, 7, 18, 3, Pal.WOOD_DARK)
			_circle(img, 17, 18, 3, Pal.WOOD_DARK)
			_px(img, 7, 18, Pal.GOLD)
			_px(img, 17, 18, Pal.GOLD)
		"juicio":
			_poly(img, [[4, 14], [17, 6], [19, 9], [6, 17]], Pal.GOLD)
			_rect(img, 17, 4, 4, 8, Pal.GOLD_DARK)
			_line(img, 3, 21, 9, 19, Pal.GOLD_LIGHT)
			_line(img, 2, 10, 5, 12, Pal.GOLD_LIGHT)
		"colmena":
			for c in [[8, 8], [16, 8], [12, 15], [4, 15], [20, 15]]:
				_poly(img, [[c[0] - 3, c[1] - 2], [c[0], c[1] - 4], [c[0] + 3, c[1] - 2], [c[0] + 3, c[1] + 2], [c[0], c[1] + 4], [c[0] - 3, c[1] + 2]], Pal.GOLD)
				_px(img, c[0], c[1], Pal.GOLD_DARK)
		"dado":
			_rect(img, 5, 5, 14, 14, Pal.WHITE)
			_rect(img, 5, 17, 14, 2, Pal.IVORY_SHADE)
			for q in [[8, 8], [15, 8], [11, 11], [8, 15], [15, 15]]:
				_px(img, q[0], q[1], Pal.MULT)
				_px(img, q[0] + 1, q[1], Pal.MULT)
		# ---- capos nuevos
		"el_gringo":
			_face(img, Pal.GOLD_LIGHT)
			_hat(img, Color("c8a060"), Color("7a5a2a"))
			_rect(img, 3, 7, 18, 1, Color("c8a060"))
			_mouth(img)
		"la_monja":
			_ellipse(img, 12, 12, 9, 10, Pal.INK)
			_face(img, Pal.WHITE)
			_rect(img, 6, 5, 12, 2, Pal.WHITE)
			_mouth(img, Pal.MULT_DARK)
			_rect(img, 11, 19, 2, 4, Pal.GOLD)
		"el_zurdo":
			_face(img, Color("5a3a22"))
			_mouth(img)
			_rect(img, 1, 14, 4, 6, SKIN)
			_rect(img, 1, 13, 4, 2, Pal.IVORY)
		"el_apurado":
			_face(img, Pal.WOOD)
			_mouth(img)
			_line(img, 19, 4, 23, 4, Pal.GRAY_LIGHT)
			_line(img, 18, 8, 23, 8, Pal.GRAY_LIGHT)
			_line(img, 19, 12, 23, 12, Pal.GRAY_LIGHT)
			_px(img, 17, 10, Color("7fd4e6"))
		"el_sordo":
			_face(img, Pal.GRAY)
			_mouth(img)
			_circle(img, 5, 12, 2.5, Pal.MULT)
			_circle(img, 19, 12, 2.5, Pal.MULT)
			_rect(img, 5, 4, 14, 1, Pal.MULT_DARK)
		"el_ciego":
			_face(img, Pal.GRAY_LIGHT)
			_rect(img, 7, 11, 10, 3, Pal.INK)
			_mouth(img)
			_line(img, 20, 10, 22, 23, Pal.WHITE)
		"la_gitana":
			_face(img, Pal.INK)
			_rect(img, 5, 5, 14, 3, Pal.MULT)
			_px(img, 6, 13, Pal.GOLD)
			_px(img, 18, 13, Pal.GOLD)
			_mouth(img, Pal.MULT)
		"el_viejo":
			_face(img, Pal.GRAY_LIGHT)
			_rect(img, 8, 15, 8, 4, Pal.GRAY_LIGHT)
			_rect(img, 8, 11, 3, 2, Pal.GOLD_DARK)
			_rect(img, 13, 11, 3, 2, Pal.GOLD_DARK)
		"el_payador":
			_face(img)
			_hat(img, Color("2a2a2a"), Color("8a6a3a"))
			_mouth(img)
			_ellipse(img, 20, 19, 3, 4, Pal.WOOD_LIGHT)
			_line(img, 20, 15, 23, 7, Pal.WOOD)
		"la_heladera":
			_rect(img, 5, 2, 14, 20, Color("dfeef2"))
			_rect(img, 5, 9, 14, 1, Pal.GRAY)
			_rect(img, 16, 4, 1, 3, Pal.GRAY)
			_rect(img, 16, 12, 1, 5, Pal.GRAY)
			_px(img, 8, 5, Color("7fd4e6"))
			_px(img, 9, 14, Color("7fd4e6"))
		"el_doctor":
			_face(img, Pal.GRAY)
			_rect(img, 6, 20, 12, 4, Pal.WHITE)
			_ring(img, 12, 7, 2, Pal.GRAY_LIGHT)
			_mouth(img)
			_line(img, 9, 19, 12, 22, Pal.GRAY_DARK)
		"el_contrabandista":
			_face(img, Pal.INK)
			_hat(img, Color("3a3a2a"), Pal.INK)
			_rect(img, 7, 15, 10, 3, Pal.INK)
			_text(img, 18, 17, "$", Pal.GOLD)
		# ---- Capos que meten mano
		"el_carterista":
			_face(img, Pal.WOOD_BLACK)
			_rect(img, 6, 10, 12, 3, Pal.INK)  # antifaz
			_px(img, 9, 11, Pal.WHITE)
			_px(img, 14, 11, Pal.WHITE)
			_rect(img, 10, 16, 4, 1, Color("7a3b2a"))
			_rect(img, 16, 17, 6, 4, SKIN)  # mano robando
			_rect(img, 17, 16, 1, 1, SKIN)
			_rect(img, 19, 16, 1, 1, SKIN)
			_rect(img, 18, 21, 5, 3, Pal.IVORY)
			_px(img, 20, 22, Pal.MULT)
		"el_barajador":
			_face(img, Color("8a4a2a"))
			_rect(img, 6, 21, 12, 3, Color("6a2a4a"))
			_mouth(img)
			_px(img, 10, 16, Pal.WHITE)
			_rect(img, 1, 13, 5, 8, Pal.IVORY)
			_rect(img, 18, 13, 5, 8, Pal.IVORY)
			_px(img, 3, 15, Pal.CHIPS)
			_px(img, 3, 18, Pal.MULT)
			_px(img, 20, 16, Pal.MULT)
			_line(img, 6, 12, 17, 12, Color(Pal.GOLD_LIGHT, 1.0))
		"el_ilusionista":
			_face(img, Pal.WHITE)
			_rect(img, 7, 0, 10, 6, Pal.INK.lightened(0.15))  # galera
			_rect(img, 4, 6, 16, 2, Pal.INK.lightened(0.15))
			_rect(img, 7, 4, 10, 1, Pal.MULT_DARK)
			_rect(img, 9, 15, 6, 1, Pal.INK)  # bigote
			_px(img, 8, 16, Pal.INK)
			_px(img, 15, 16, Pal.INK)
			_line(img, 18, 22, 23, 14, Pal.INK)  # varita
			_px(img, 23, 13, Pal.WHITE)
			_px(img, 22, 12, Pal.GOLD_LIGHT)
		"el_escribano":
			_face(img, Pal.GRAY)
			_ring(img, 9, 12, 2, Pal.GOLD_DARK)
			_ring(img, 14, 12, 2, Pal.GOLD_DARK)
			_rect(img, 10, 16, 4, 1, Color("7a3b2a"))
			_rect(img, 6, 21, 12, 3, Pal.INK.lightened(0.1))
			_rect(img, 17, 16, 6, 5, Pal.GOLD)  # candado
			_ring(img, 20, 15, 2, Pal.GRAY_LIGHT)
			_px(img, 20, 18, Pal.INK)
		"el_albanil":
			_face(img)
			_rect(img, 6, 3, 12, 5, Pal.GOLD)  # casco
			_rect(img, 4, 7, 16, 1, Pal.GOLD_DARK)
			_rect(img, 11, 3, 2, 4, Pal.GOLD_LIGHT)
			_mouth(img)
			_rect(img, 6, 21, 12, 3, Pal.ORANGE)
			_rect(img, 17, 17, 6, 4, Pal.MULT_DARK)  # ladrillo
			_rect(img, 17, 18, 6, 1, Pal.MULT_LIGHT)
		"el_barrendero":
			_face(img, Pal.GRAY_DARK)
			_rect(img, 6, 4, 12, 3, Pal.CHIPS_DARK)  # gorra
			_rect(img, 12, 7, 8, 1, Pal.CHIPS_DARK)
			_mouth(img)
			_rect(img, 6, 21, 12, 3, Pal.ORANGE)
			_line(img, 20, 3, 20, 17, Pal.WOOD)  # escoba
			_rect(img, 17, 17, 7, 5, Color("d8b04a"))
			for x in range(17, 24, 2):
				_px(img, x, 22, Color("a8803a"))
		_:
			return false
	return true
