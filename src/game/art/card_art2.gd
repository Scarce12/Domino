class_name CardArt2
extends RefCounted
## Diseño nuevo de las cartas de la tienda ("de lujo"). Cada tipo tiene su propia silueta para
## reconocerlo de un vistazo:
##   Amuleto: marco de metal del color de la rareza, un rincón del bar iluminado por una lámpara
##            y una cinta con las gemas de rareza que sobresale de la carta.
##   Estampita: papel con borde de puntilla calada, cielo pintado con aureola y rayos.
##   Tiza: pizarrón con marco de madera, la jugada dibujada en tiza y el borrador en el estante.
##   Sobre: paquete metalizado con los extremos sellados en zigzag y una etiqueta.
##   Pacto: pergamino enrollado con bordes quemados y sello de lacre con cintas.
## Mismo tamaño que las cartas clásicas (38x54) para no tocar ningún armado de pantalla.
## El diseño anterior sigue en PixelArt y se elige en Opciones.

const W := 38
const H := 54
const GLYPHS := Icons.GLYPHS


# ------------------------------------------------------------------ utilidades

static func _img() -> Image:
	return Image.create_empty(W, H, false, Image.FORMAT_RGBA8)


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < W and y < H:
		img.set_pixel(x, y, c)


## Mezcla un color semitransparente sobre lo que ya hay.
static func _blend(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < W and y < H:
		var under := img.get_pixel(x, y)
		if under.a > 0.0:
			img.set_pixel(x, y, Color(under.lerp(c, c.a), under.a))


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_px(img, xx, yy, c)


static func _bayer(x: int, y: int) -> float:
	return PixelArt.BAYER[y % 4][x % 4] / 16.0


## Elige uno de varios tonos según un nivel (0..1) con tramado, como el pixel art de verdad.
static func _tone(tones: Array, level: float, x: int, y: int) -> Color:
	var n := tones.size() - 1
	var v := clampf(level, 0.0, 1.0) * n + (_bayer(x, y) - 0.5) * 0.85
	return tones[clampi(int(roundf(v)), 0, n)]


static func _alpha(img: Image, x: int, y: int) -> float:
	if x < 0 or y < 0 or x >= W or y >= H:
		return 0.0
	return img.get_pixel(x, y).a


## Contorno interior: todo píxel opaco que toca el vacío pasa a ser borde.
static func _outline(img: Image, c: Color = Pal.INK) -> void:
	var src := img.duplicate() as Image
	for y in H:
		for x in W:
			if src.get_pixel(x, y).a < 0.5:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx < 0 or ny < 0 or nx >= W or ny >= H or src.get_pixel(nx, ny).a < 0.5:
					img.set_pixel(x, y, c)
					break


## Pega el ícono (24x24) con un halo de luz alrededor de la silueta.
static func _icon(img: Image, id: String, ox: int, oy: int, glow: Color, clip: Rect2i) -> void:
	var icon := Icons.get_icon(id)
	var s := icon.get_width()
	for y in range(-2, s + 2):
		for x in range(-2, s + 2):
			var px := ox + x
			var py := oy + y
			if not clip.has_point(Vector2i(px, py)):
				continue
			if x >= 0 and y >= 0 and x < s and y < s and icon.get_pixel(x, y).a > 0.5:
				continue
			var near := 9.0
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var ix := x + dx
					var iy := y + dy
					if ix >= 0 and iy >= 0 and ix < s and iy < s and icon.get_pixel(ix, iy).a > 0.5:
						near = minf(near, Vector2(dx, dy).length())
			if near <= 1.5:
				_blend(img, px, py, Color(glow, 0.45))
			elif near <= 2.3:
				_blend(img, px, py, Color(glow, 0.2))
	img.blend_rect(icon, Rect2i(0, 0, s, s), Vector2i(ox, oy))


## Rombito de 5x5 (gemas de rareza).
static func _diamond(img: Image, cx: int, y: int, c: Color) -> void:
	for row in 5:
		var half := 2 - absi(row - 2)
		for dx in range(-half, half + 1):
			var col := c.lightened(0.3) if row < 2 else (c if row == 2 else c.darkened(0.3))
			if dx == half and row != 0:
				col = col.darkened(0.15)
			_px(img, cx + dx, y + row, col)
	_px(img, cx - 1, y + 1, Pal.WHITE)


## Texto de tiza con los glifos de 3x5 de los íconos.
static func _chalk_text(img: Image, x: int, y: int, text: String, c: Color, scale: int, rng: RandomNumberGenerator) -> void:
	for ch in text:
		if GLYPHS.has(ch):
			var g: Array = GLYPHS[ch]
			for row in g.size():
				for col in 3:
					if g[row][col] == "#":
						for sy in scale:
							for sx in scale:
								_px(img, x + col * scale + sx, y + row * scale + sy, Color(c, rng.randf_range(0.7, 1.0)))
		x += 4 * scale


# ------------------------------------------------------------------ amuleto

## Ventana del amuleto (interior) y cinta de rareza.
const AM_WIN := Rect2i(5, 5, 28, 36)


static func amuleto(id: String, rarity: int) -> Image:
	var col: Color = Pal.RARITY.get(rarity, Pal.RARITY[0])
	var legend := rarity >= 3
	var metal := Pal.GOLD if legend else col
	var img := _img()
	var rng := RandomNumberGenerator.new()
	rng.seed = id.hash()

	# Silueta con esquinas redondeadas: cara (filas 0..49) y espesor (50..51)
	for y in 52:
		for x in W:
			var cx := mini(x, W - 1 - x)
			var cy := mini(y, 51 - y)
			if cx + cy < 2:
				continue
			var t := float(y) / 50.0
			var c := metal.lightened(0.3).lerp(metal.darkened(0.35), t)
			if y == 2 or y == 3:
				c = c.lightened(0.3)  # brillo del metal
			if x <= 2:
				c = c.lightened(0.12)
			elif x >= W - 3:
				c = c.darkened(0.18)
			if y >= 50:
				c = metal.darkened(0.55 if y == 50 else 0.7)
			img.set_pixel(x, y, c)
	# Bisel interior del marco
	_rect(img, 2, 1, W - 4, 1, metal.lightened(0.5))

	# Ventana: un rincón del bar con una lámpara colgando
	var win := AM_WIN
	_rect(img, win.position.x - 1, win.position.y - 1, win.size.x + 2, win.size.y + 2, Pal.INK)
	var deep := Pal.SLATE.lerp(col, 0.3).darkened(0.45)
	var mid := Pal.SLATE.lerp(col, 0.45).darkened(0.15)
	var lit := col.lerp(Pal.GOLD_LIGHT, 0.4)
	var tones := [deep, deep.lerp(mid, 0.5), mid, mid.lerp(lit, 0.55), lit]
	var floor_y := win.end.y - 8
	var cxf := win.position.x + win.size.x / 2.0 - 0.5
	for y in range(win.position.y, win.end.y):
		for x in range(win.position.x, win.end.x):
			var c: Color
			if y < floor_y:
				# pared con el cono de luz de la lámpara
				var hw := 2.5 + (y - win.position.y) * 0.5
				var inside := 1.0 - absf(x - cxf) / hw
				var level := 0.18 + clampf(inside, 0.0, 1.0) * 0.75
				level += 0.12 * (1.0 - float(y - win.position.y) / (floor_y - win.position.y))
				match rarity:
					0:  # empapelado a rayas
						if (x - win.position.x) % 4 == 0:
							level -= 0.14
					1:  # rombos
						if (x + y) % 6 == 0 or (x - y + 60) % 6 == 0:
							level += 0.1
					2:  # cortinado de terciopelo
						level += sin((x - win.position.x) * 1.1) * 0.12
				c = _tone(tones, level, x, y)
			else:
				# mostrador de madera con la luz que cae
				var wood := [Pal.WOOD_DARK, Pal.WOOD, Pal.WOOD_LIGHT, Pal.WOOD_SHINE]
				var pool := 1.0 - Vector2((x - cxf) / 11.0, (y - floor_y - 2.0) / 3.0).length()
				var level := 0.3 + clampf(pool, 0.0, 1.0) * 0.6 - (y - floor_y) * 0.04
				if y == floor_y:
					level = 0.95
				c = _tone(wood, level, x, y)
				if (x * 7 + y * 3) % 13 == 0 and y > floor_y:
					c = c.darkened(0.12)
			img.set_pixel(x, y, c)
	# Estrellas para los legendarios
	if legend:
		for i in 9:
			var sx := rng.randi_range(win.position.x + 1, win.end.x - 2)
			var sy := rng.randi_range(win.position.y + 4, floor_y - 3)
			_px(img, sx, sy, Pal.WHITE)
			if i % 3 == 0:
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					_blend(img, sx + d.x, sy + d.y, Color(Pal.GOLD_LIGHT, 0.6))
	# Sombra del objeto sobre el mostrador
	for y in range(floor_y + 1, floor_y + 4):
		for x in range(win.position.x, win.end.x):
			var d := Vector2((x - cxf - 1.0) / 9.0, (y - floor_y - 2.0) / 1.6).length()
			if d < 1.0:
				_blend(img, x, y, Color(Pal.INK, 0.45))
	# Lámpara
	var lx := int(cxf)
	_rect(img, lx - 1, win.position.y, 3, 1, Pal.INK)
	_rect(img, lx - 3, win.position.y + 1, 7, 1, Pal.CHARCOAL)
	_rect(img, lx - 4, win.position.y + 2, 9, 1, Pal.GOLD_DARK)
	_px(img, lx - 3, win.position.y + 1, Pal.GOLD_DARK)
	_rect(img, lx - 1, win.position.y + 3, 3, 1, Pal.GOLD_LIGHT)
	_px(img, lx, win.position.y + 3, Pal.WHITE)
	# Sombra del marco sobre la ventana
	for x in range(win.position.x, win.end.x):
		_blend(img, x, win.position.y, Color(Pal.INK, 0.35))

	_icon(img, id, win.position.x + 2, win.position.y + 4, lit.lightened(0.3), win)

	# Filete dorado (raros) o esmalte violeta (legendarios) alrededor de la ventana
	if rarity >= 2:
		var trim := Pal.GOLD_LIGHT if rarity == 2 else Pal.NEON_PURPLE.lightened(0.25)
		var r := win.grow(2)
		_rect(img, r.position.x, r.position.y, r.size.x, 1, trim)
		_rect(img, r.position.x, r.position.y, 1, r.size.y, trim.darkened(0.1))
		_rect(img, r.end.x - 1, r.position.y, 1, r.size.y, trim.darkened(0.3))
	# Remaches
	for p in [Vector2i(1, 1), Vector2i(W - 3, 1)]:
		_px(img, p.x + 1, p.y + 1, Pal.GOLD_LIGHT if not legend else Pal.NEON_PURPLE.lightened(0.4))
	if legend:
		# corona de gema arriba al centro
		var gx := W / 2
		_rect(img, gx - 3, 0, 6, 4, Pal.INK)
		_rect(img, gx - 2, 1, 4, 2, Pal.NEON_PURPLE.lightened(0.2))
		_px(img, gx - 2, 1, Pal.WHITE)

	# Cinta de rareza que sobresale de la carta
	var ribbon := col if not legend else Pal.NEON_PURPLE
	var ry := 42
	for side in [0, 1]:
		var x0 := 0 if side == 0 else W - 5
		for y in range(ry + 2, ry + 9):
			for x in range(x0, x0 + 5):
				img.set_pixel(x, y, ribbon.darkened(0.45))
		# muesca en la punta
		var nx := 0 if side == 0 else W - 1
		var dir := 1 if side == 0 else -1
		img.set_pixel(nx, ry + 5, Color.TRANSPARENT)
		img.set_pixel(nx, ry + 4, Color.TRANSPARENT)
		img.set_pixel(nx, ry + 6, Color.TRANSPARENT)
		img.set_pixel(nx + dir, ry + 5, Color.TRANSPARENT)
	for y in range(ry, ry + 7):
		for x in range(2, W - 2):
			var c := ribbon
			if y == ry:
				c = Pal.INK
			elif y == ry + 1:
				c = ribbon.lightened(0.3)
			elif y >= ry + 5:
				c = ribbon.darkened(0.3)
			img.set_pixel(x, y, c)
	_rect(img, 2, ry + 6, W - 4, 1, Pal.INK)
	_rect(img, 2, ry, 1, 7, Pal.INK)
	_rect(img, W - 3, ry, 1, 7, Pal.INK)
	var count := rarity + 1
	var step := 7
	var x0 := W / 2 - ((count - 1) * step) / 2
	var gem := Pal.GOLD_LIGHT if not legend else Pal.WHITE
	for i in count:
		_diamond(img, x0 + i * step, ry + 1, gem.darkened(0.1))
	_outline(img)
	return img


# ------------------------------------------------------------------ estampita

const PAPER := Color("f3ead6")
const PAPER_SHADE := Color("dccca8")
const LACE_EDGE := Color("9c8256")


static func estampita(id: String) -> Image:
	var img := _img()
	var bottom := 51
	# Papel con borde de puntilla: dientes, una fila llena y agujeritos calados
	for y in bottom + 1:
		for x in W:
			var dx := mini(x, W - 1 - x)
			var dy := mini(y, bottom - y)
			var d := mini(dx, dy)
			var s := x if dy <= dx else y
			var c := PAPER
			if d == 0:
				if s % 4 == 0 or s % 4 == 3:
					continue
				c = PAPER_SHADE
			elif d == 1:
				c = PAPER_SHADE
			elif d == 2 and s % 4 == 1:
				continue  # agujerito
			elif d == 2:
				c = PAPER_SHADE.lerp(PAPER, 0.5)
			if dx < 2 and dy < 2:
				continue
			img.set_pixel(x, y, c)
	# Doble filete dorado
	for y in range(3, bottom - 2):
		for x in range(3, W - 3):
			var d := mini(mini(x - 3, W - 4 - x), mini(y - 3, bottom - 3 - y))
			if d == 0:
				img.set_pixel(x, y, Pal.GOLD)
			elif d == 1:
				img.set_pixel(x, y, Pal.GOLD_LIGHT.lerp(PAPER, 0.4))

	# Ventana con arco: cielo pintado, rayos y aureola
	var left := 6
	var right := W - 7
	var top := 6
	var win_bottom := 37
	var cx := (left + right) / 2.0
	var cy := 20.0
	var sky := [Color("2f4b8f"), Color("4a6fb5"), Color("86a9d6"), Color("c9d6d8"), Color("f2dca0")]
	for x in range(left, right + 1):
		var ax := absf(x - cx) / ((right - left) / 2.0)
		var arch_top := top + int(roundf(ax * ax * 6.0))
		for y in range(arch_top, win_bottom + 1):
			var edge := x == left or x == right or y == arch_top or y == win_bottom
			if edge:
				img.set_pixel(x, y, Pal.GOLD_DARK)
				continue
			var t := float(y - top) / float(win_bottom - top)
			var c := _tone(sky, t * 1.05, x, y)
			var ang := atan2(y - cy, x - cx)
			if int(floor((ang + PI) / (PI / 10.0))) % 2 == 0:
				c = c.lerp(Pal.GOLD_LIGHT, 0.22)
			var r := Vector2(x - cx, (y - cy) * 1.1).length()
			if r < 9.0:
				c = c.lerp(Color("fff6d8"), (1.0 - r / 9.0) * 0.8)
			img.set_pixel(x, y, c)
	# Nubes al pie del cielo
	for i in 5:
		var nx := left + 2 + i * 5
		var ny := win_bottom - 3 + (i % 2)
		for yy in range(-1, 2):
			for xx in range(-3, 4):
				if Vector2(xx / 3.0, yy / 1.4).length() <= 1.0 and ny + yy < win_bottom:
					_px(img, nx + xx, ny + yy, Pal.WHITE if yy < 1 else Color("e6e2d8"))
	# Aureola
	for y in range(top, win_bottom):
		for x in range(left + 1, right):
			var r := Vector2(x - cx, y - cy).length()
			if absf(r - 10.5) < 0.5:
				_blend(img, x, y, Color(Pal.GOLD_LIGHT, 0.9))
	_icon(img, id, int(cx) - 11, int(cy) - 12, Color("fff6d8"), Rect2i(left + 1, top, right - left - 1, win_bottom - top))

	# Cartelito al pie con un corazón y dos estrellas
	var by := 40
	_rect(img, 8, by, W - 16, 8, Pal.GOLD_DARK)
	_rect(img, 9, by + 1, W - 18, 6, Color("fbf3df"))
	_rect(img, 9, by + 1, W - 18, 1, Pal.WHITE)
	var hx := W / 2 - 2
	for p in [[1, 0], [3, 0], [0, 1], [1, 1], [2, 1], [3, 1], [4, 1], [1, 2], [2, 2], [3, 2], [2, 3]]:
		_px(img, hx + p[0], by + 2 + p[1], Pal.MULT)
	_px(img, hx + 1, by + 2, Pal.MULT_LIGHT)
	for sx in [11, W - 13]:
		_px(img, sx, by + 3, Pal.GOLD)
		_px(img, sx - 1, by + 4, Pal.GOLD_DARK)
		_px(img, sx + 1, by + 4, Pal.GOLD_DARK)
		_px(img, sx, by + 4, Pal.GOLD_LIGHT)
		_px(img, sx, by + 5, Pal.GOLD_DARK)
	_outline(img, LACE_EDGE)
	return img


# ------------------------------------------------------------------ tiza

## Dibujo de cada jugada: [mitad de arriba, mitad de abajo, desplazamiento vertical].
const CHALK_PLAYS := {
	Scoring.Jugada.SUELTA: [[2, 5, 0]],
	Scoring.Jugada.PAREJA: [[2, 5, 0], [5, 3, 0]],
	Scoring.Jugada.DOBLE: [[4, 4, 0]],
	Scoring.Jugada.TRIO: [[1, 2, 0], [2, 6, 0], [6, 3, 0]],
	Scoring.Jugada.PALO: [[3, 1, 0], [3, 5, 0], [3, 6, 0]],
	Scoring.Jugada.ESCALERA: [[1, 2, 2], [2, 3, 1], [3, 4, 0]],
	Scoring.Jugada.DOBLE_DOBLE: [[2, 2, 0], [5, 5, 0]],
	Scoring.Jugada.CAPICUA: [[4, 1, 0], [1, 6, 0], [6, 4, 0]],
	Scoring.Jugada.CAPICUA_REAL: [[4, 2, 0], [2, 2, 0], [2, 4, 0]],
}


static func tiza(jugada: int) -> Image:
	var img := _img()
	var rng := RandomNumberGenerator.new()
	rng.seed = jugada * 7919
	var wood := [Pal.WOOD_DARK, Pal.WOOD, Pal.WOOD_LIGHT]
	# Marco de madera con veta
	for y in 50:
		for x in W:
			if (x == 0 or x == W - 1) and (y == 0 or y == 49):
				continue
			var level := 0.55 + sin(y * 0.9 + x * 0.15) * 0.18
			if x <= 1 or y <= 1:
				level += 0.3
			elif x >= W - 2:
				level -= 0.3
			img.set_pixel(x, y, _tone(wood, level, x, y))
	# Pizarra
	var bx := 4
	var by := 4
	var bw := W - 8
	var bh := 36
	_rect(img, bx - 1, by - 1, bw + 2, bh + 2, Pal.WOOD_BLACK)
	var slate := [Color("16201c"), Color("1e2b26"), Color("27372f"), Color("31443a")]
	for y in range(by, by + bh):
		for x in range(bx, bx + bw):
			var smudge := 0.35 + sin(x * 0.35 + y * 0.12) * 0.12 + sin(y * 0.5 - x * 0.2) * 0.08
			img.set_pixel(x, y, _tone(slate, smudge, x, y))
	# Polvo de tiza borrado
	for i in 14:
		_blend(img, rng.randi_range(bx, bx + bw - 1), rng.randi_range(by, by + bh - 1), Color(Pal.CHALK, 0.12))
	var chalk := Pal.CHALK
	# La jugada dibujada en tiza
	var tiles: Array = CHALK_PLAYS.get(jugada, [[2, 5, 0]])
	var tw := 7
	var gap := 2
	var total := tiles.size() * tw + (tiles.size() - 1) * gap
	var x := bx + (bw - total) / 2
	for t in tiles:
		var ty: int = by + 3 + int(t[2])
		for yy in 13:
			for xx in tw:
				if (xx == 0 or xx == tw - 1) and (yy == 0 or yy == 12):
					continue
				var border := xx == 0 or xx == tw - 1 or yy == 0 or yy == 12
				var middle := yy == 6
				var c := Color(chalk, rng.randf_range(0.75, 1.0))
				if not border:
					c = Color(chalk, rng.randf_range(0.5, 0.7)) if not middle else Color("27372f")
				_blend(img, x + xx, ty + yy, c)
		_chalk_pips(img, x + 1, ty + 1, int(t[0]))
		_chalk_pips(img, x + 1, ty + 7, int(t[1]))
		x += tw + gap
	if jugada == Scoring.Jugada.CAPICUA_REAL:
		# coronita de tiza amarilla
		var kx := bx + bw / 2
		for p in [[-3, 0], [0, -1], [3, 0], [-3, 1], [-2, 1], [-1, 1], [0, 1], [1, 1], [2, 1], [3, 1]]:
			_px(img, kx + p[0], by + 1 + p[1] + 1, Pal.GOLD_LIGHT)
	# Subrayado ondulado
	for xx in range(bx + 4, bx + bw - 4):
		_px(img, xx, by + 20 + int(roundf(sin(xx * 0.9))), Color(chalk, rng.randf_range(0.5, 0.85)))
	# "+1" y una flecha para arriba
	_chalk_text(img, bx + 6, by + 24, "+1", chalk, 2, rng)
	var ax := bx + bw - 8
	var ay := by + 24
	for i in 10:
		_px(img, ax + 2, ay + i, Color(Pal.CHIPS_LIGHT, rng.randf_range(0.7, 1.0)))
		_px(img, ax + 3, ay + i, Color(Pal.CHIPS_LIGHT, rng.randf_range(0.6, 0.9)))
	for i in 3:
		_px(img, ax + 2 - i - 1, ay + i + 1, Pal.CHIPS_LIGHT)
		_px(img, ax + 3 + i + 1, ay + i + 1, Pal.CHIPS_LIGHT)
	# Estante con la tiza y el borrador
	var ly := by + bh + 1
	for y in range(ly, ly + 8):
		for xx in W:
			var c: Color = Pal.WOOD_SHINE if y == ly else (Pal.WOOD_LIGHT if y < ly + 3 else (Pal.WOOD if y < ly + 6 else Pal.WOOD_DARK))
			img.set_pixel(xx, y, c)
	_rect(img, 7, ly - 2, 9, 2, Pal.WHITE)
	_rect(img, 7, ly - 1, 9, 1, Pal.CHALK_DIM)
	_px(img, 15, ly - 2, Pal.CHALK)
	_rect(img, 21, ly - 4, 10, 2, Pal.WOOD_SHINE)
	_rect(img, 21, ly - 2, 10, 2, Pal.GRAY_DARK)
	_rect(img, 21, ly - 4, 10, 1, Pal.GOLD_LIGHT.lerp(Pal.WOOD_SHINE, 0.6))
	_outline(img)
	return img


static func _chalk_pips(img: Image, x: int, y: int, v: int) -> void:
	var c: Color = Pal.PIP_COLORS.get(v, Pal.INK).darkened(0.1)
	for idx in PixelArt.PIP_LAYOUT.get(v, []):
		_px(img, x + (idx % 3) * 2, y + (idx / 3) * 2, c)


# ------------------------------------------------------------------ sobre

const SOBRE_COLORS := {"fichas": Color("9c2a3c"), "estampitas": Color("c08a1e"), "tizas": Color("2a5fa0")}


static func sobre(id: String) -> Image:
	var col: Color = SOBRE_COLORS.get(id, Pal.MULT)
	var img := _img()
	var x0 := 2
	var x1 := W - 3
	var cx := (x0 + x1) / 2.0
	var foil := [col.darkened(0.55), col.darkened(0.3), col, col.lightened(0.25), col.lightened(0.5)]
	for y in 53:
		for x in range(x0, x1 + 1):
			var crimp := y < 5 or y > 47
			if (y == 0 or y == 52) and (x - x0) % 3 == 1:
				continue  # dientes del sellado
			var c: Color
			if crimp:
				c = col.lightened(0.2) if x % 2 == 0 else col.darkened(0.25)
				if y == 4 or y == 48:
					c = col.darkened(0.5)
			else:
				var curve := cos((x - cx) / (x1 - x0) * PI * 0.95)
				var level := 0.15 + curve * 0.6
				var band := (x + y) % 28
				if band < 3:
					level += 0.45
				elif band == 5:
					level += 0.25
				c = _tone(foil, level, x, y)
			img.set_pixel(x, y, c)
	# Línea de "abrir acá"
	for x in range(x0 + 2, x1 - 1):
		if x % 3 != 0:
			_blend(img, x, 7, Color(Pal.WHITE, 0.55))
	# Etiqueta con el ícono
	var lx := x0 + 3
	var lw := x1 - x0 - 5
	var ly := 10
	var lh := 30
	for y in range(ly, ly + lh):
		for x in range(lx, lx + lw):
			var corner := (x == lx or x == lx + lw - 1) and (y == ly or y == ly + lh - 1)
			if corner:
				continue
			var border := x == lx or x == lx + lw - 1 or y == ly or y == ly + lh - 1
			var c := Pal.INK if border else PAPER
			if not border:
				var r := Vector2((x - cx) / 14.0, (y - ly - lh / 2.0) / 15.0).length()
				c = PAPER.lerp(col.lightened(0.55), clampf(r, 0.0, 1.0) * 0.6)
				if x == lx + 1 or y == ly + 1:
					c = Pal.WHITE
			img.set_pixel(x, y, c)
	_icon(img, "sobre_%s" % id, int(cx) - 11, ly + 3, Pal.WHITE, Rect2i(lx + 1, ly + 1, lw - 2, lh - 2))
	# Abanico de cartas abajo
	var fx := int(cx) - 6
	var fy := 42
	for i in 3:
		var yy := fy + (1 if i != 1 else 0)
		_rect(img, fx + i * 4, yy, 5, 5, Pal.INK)
		_rect(img, fx + i * 4 + 1, yy + 1, 3, 3, [Pal.MULT_LIGHT, Pal.GOLD_LIGHT, Pal.CHIPS_LIGHT][i])
	_outline(img)
	return img


# ------------------------------------------------------------------ pacto

const PARCHMENT := [Color("8f6a3c"), Color("c4a46c"), Color("e2cc98"), Color("f2e4bc")]


static func pacto(id: String) -> Image:
	var img := _img()
	var rng := RandomNumberGenerator.new()
	rng.seed = id.hash()
	# Papel con manchas y bordes quemados
	var px0 := 4
	var px1 := W - 5
	for y in range(4, 47):
		for x in range(px0, px1 + 1):
			var stain := 0.72 + sin(x * 0.7 + y * 0.3) * 0.06 + sin(y * 0.45 - x * 0.2) * 0.07
			var edge := mini(x - px0, px1 - x)
			if edge == 0:
				stain = 0.0
			elif edge == 1:
				stain -= 0.35
			img.set_pixel(x, y, _tone(PARCHMENT, stain, x, y))
	# brasas en los bordes
	for i in 10:
		var ex := px0 if i % 2 == 0 else px1
		var ey := rng.randi_range(8, 42)
		_px(img, ex, ey, Pal.ORANGE if i % 3 else Pal.GOLD_LIGHT)
	# Rollos arriba y abajo
	for ry in [1, 43]:
		var shades := [Pal.WOOD_DARK, PARCHMENT[1], PARCHMENT[3], PARCHMENT[2], PARCHMENT[1], PARCHMENT[0]]
		for i in 6:
			for x in range(1, W - 1):
				img.set_pixel(x, ry + i, shades[i])
		# espiral en las puntas
		for side in [1, W - 4]:
			_rect(img, side, ry + 1, 3, 4, PARCHMENT[0])
			_px(img, side + 1, ry + 2, PARCHMENT[2])
			_px(img, side + 1, ry + 3, Pal.WOOD_DARK)
	_icon(img, Pactos.DEFS[id]["icon"] if Pactos.DEFS.has(id) else id, W / 2 - 12, 9,
			Color("fff0c0"), Rect2i(px0 + 1, 7, px1 - px0 - 1, 36))
	# Renglones del contrato
	for i in 2:
		var ly := 35 + i * 3
		var len := 20 - i * 6
		for x in range(9, 9 + len):
			if rng.randf() < 0.85:
				_px(img, x, ly + (1 if rng.randf() < 0.2 else 0), Color("6b4a2a"))
	# Firma con garabato rojo
	for x in range(22, 29):
		_px(img, x, 38 + int(roundf(sin(x * 1.3))), Pal.MULT_DARK)
	# Sello de lacre con dos cintas
	var wax := Color("a8202c")
	var scx := W / 2
	var scy := 47
	for t in [-3, 2]:
		for y in range(scy + 2, H):
			_rect(img, scx + t, y, 2, 1, Pal.MULT_DARK if y < H - 1 else Color.TRANSPARENT)
		_px(img, scx + t + (1 if t < 0 else 0), H - 1, Pal.MULT_DARK)
	for y in range(-4, 5):
		for x in range(-4, 5):
			var d := Vector2(x, y).length()
			if d <= 4.3:
				var c := wax.lightened(0.25) if x + y < -2 else wax
				if d > 3.4:
					c = wax.darkened(0.3)
				_px(img, scx + x, scy + y, c)
	_rect(img, scx - 1, scy - 1, 3, 3, wax.darkened(0.4))
	_px(img, scx, scy, Pal.GOLD)
	_outline(img)
	return img
