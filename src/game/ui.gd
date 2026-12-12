class_name UI
extends RefCounted
## Tema visual y fábricas de controles en pixel art. Tipografía: Monogram a 16 (normal) y 32 (grande),
## que son los tamaños donde cada píxel de la fuente cae justo en la grilla de 640x360.

const SMALL := 16
const BIG := 32

const FONT_PATH := "res://assets/fonts/monogram-extended.ttf"

## Ancho útil del escenario. El juego se diseña en 640x360; en pantallas más anchas (celulares
## 19.5:9 o 20:9, monitores ultrawide) la ronda, la tienda y el inicio se estiran hasta este ancho.
static var W := 640.0


## Botón chico para abrir la pausa (Seguir, Opciones, Salir al menú). Hace lo mismo que Esc.
static func menu_button() -> Button:
	var b := button("Menú", Pal.GRAY_DARK)
	b.pressed.connect(func():
		for pressed in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.pressed = pressed
			Input.parse_input_event(ev))
	return b


static func font() -> Font:
	return load(FONT_PATH)


static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font()
	t.default_font_size = SMALL
	for type in ["Label", "Button", "LineEdit", "CheckBox", "TooltipLabel", "RichTextLabel"]:
		t.set_font_size("font_size", type, SMALL)
	t.set_color("font_color", "Label", Pal.CHALK)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.55))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_constant("line_spacing", "Label", -2)
	t.set_color("font_color", "Button", Pal.WHITE)
	t.set_color("font_hover_color", "Button", Pal.WHITE)
	t.set_color("font_pressed_color", "Button", Pal.CHALK)
	t.set_color("font_disabled_color", "Button", Color(Pal.CHALK, 0.45))
	t.set_color("font_shadow_color", "Button", Color(0, 0, 0, 0.6))
	t.set_constant("shadow_offset_x", "Button", 1)
	t.set_constant("shadow_offset_y", "Button", 1)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for st in ["normal", "hover", "pressed", "disabled"]:
		t.set_stylebox(st, "Button", PixelArt.button_style(Pal.GRAY_DARK, st))
	t.set_stylebox("panel", "TooltipPanel", PixelArt.panel_style(Pal.CHARCOAL, Pal.INK, 2, 4))
	t.set_color("font_color", "TooltipLabel", Pal.CHALK)
	# LineEdit
	t.set_stylebox("normal", "LineEdit", PixelArt.panel_style(Pal.SLATE, Pal.INK, 0, 4))
	t.set_stylebox("focus", "LineEdit", PixelArt.panel_style(Pal.SLATE_LIGHT, Pal.GOLD, 0, 4))
	t.set_color("font_color", "LineEdit", Pal.CHALK)
	t.set_color("font_placeholder_color", "LineEdit", Pal.CHALK_DIM)
	t.set_color("caret_color", "LineEdit", Pal.GOLD)
	# Sliders
	var track := StyleBoxFlat.new()
	track.bg_color = Pal.INK
	track.content_margin_top = 2
	track.content_margin_bottom = 2
	t.set_stylebox("slider", "HSlider", track)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Pal.GOLD
	fill.content_margin_top = 2
	fill.content_margin_bottom = 2
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var grab := _grabber_texture()
	t.set_icon("grabber", "HSlider", grab)
	t.set_icon("grabber_highlight", "HSlider", grab)
	# Separadores
	var sep := StyleBoxLine.new()
	sep.color = Color(Pal.CHALK, 0.18)
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)
	t.set_constant("separation", "HSeparator", 6)
	return t


static func _grabber_texture() -> Texture2D:
	var img := Image.create_empty(6, 10, false, Image.FORMAT_RGBA8)
	img.fill(Pal.INK)
	img.fill_rect(Rect2i(1, 1, 4, 8), Pal.GOLD_LIGHT)
	img.fill_rect(Rect2i(1, 7, 4, 2), Pal.GOLD_DARK)
	return ImageTexture.create_from_image(img)


static func label(text: String, size: int = SMALL, color: Color = Pal.CHALK,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if size >= BIG:
		l.add_theme_constant_override("shadow_offset_x", 2)
		l.add_theme_constant_override("shadow_offset_y", 2)
	return l


static func button(text: String, color: Color = Pal.GRAY_DARK) -> Button:
	var b := Button.new()
	b.text = text
	for st in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(st, PixelArt.button_style(color, st))
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.mouse_entered.connect(func():
		if not b.disabled:
			Sfx.play("hover", 1.0, -6.0))
	b.button_down.connect(func(): Sfx.play("button", 1.0, -3.0))
	return b


static func panel(fill: Color = Pal.CHARCOAL, pad: int = 6, border: Color = Pal.INK, lip: int = 2) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.panel_style(fill, border, lip, pad))
	return p


static func frame(inner: Color, pad: int = 8) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.frame_style(inner, pad))
	return p


## Rebote de escala (juice básico).
static func pop(node: CanvasItem, strength: float = 1.25, duration: float = 0.2) -> void:
	if node is Control:
		(node as Control).pivot_offset = (node as Control).size / 2.0
	var tw := node.create_tween()
	node.scale = Vector2.ONE * strength
	tw.tween_property(node, "scale", Vector2.ONE, Settings.t(duration)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func money_text(amount: int) -> String:
	return "$%d" % amount


static func format_number(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	var sep := "," if TranslationServer.get_locale().begins_with("en") else "."  # en inglés, 1,400
	while s.length() > 3:
		out = sep + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


static func fmt_mult(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return format_number(int(roundf(value)))
	return "%.1f" % value


## Tamaño de fuente que entra en `width` píxeles (32 si entra, si no 16).
static func fit_size(text: String, width: float) -> int:
	return BIG if text.length() * 12 <= width else SMALL


## Ventana con todas las jugadas, sus reglas y su valor actual (Fichas x Mult) según el nivel.
static func jugadas_overlay(levels: Dictionary, on_close: Callable) -> Control:
	var overlay := ColorRect.new()
	overlay.color = Color(Pal.INK, 0.85)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", PixelArt.frame_style(Pal.SLATE, 10))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	p.add_child(v)
	v.add_child(label("Jugadas", BIG, Pal.GOLD_LIGHT, HORIZONTAL_ALIGNMENT_CENTER))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 0)
	for j in Scoring.NAMES.size():
		var level: int = levels.get(j, 1)
		var base := Scoring.base_values(j, level)
		grid.add_child(label(Scoring.NAMES[j], SMALL, Pal.CHALK))
		grid.add_child(label("nv.%d" % level, SMALL, Pal.GOLD if level > 1 else Pal.CHALK_DIM))
		var val := HBoxContainer.new()
		val.add_theme_constant_override("separation", 2)
		val.add_child(label(str(base.x), SMALL, Pal.CHIPS_LIGHT))
		val.add_child(label("x", SMALL, Pal.CHALK_DIM))
		val.add_child(label(str(base.y), SMALL, Pal.MULT_LIGHT))
		grid.add_child(val)
		var rule := label(Scoring.RULES[j], SMALL, Pal.CHALK_DIM)
		rule.custom_minimum_size = Vector2(290, 0)
		rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		grid.add_child(rule)
	v.add_child(grid)
	v.add_child(label("Las fichas suman sus puntos a las Fichas.", SMALL, Pal.CHALK_DIM, HORIZONTAL_ALIGNMENT_CENTER))
	var close := button("Cerrar", Pal.ORANGE)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func():
		overlay.queue_free()
		on_close.call())
	v.add_child(close)
	overlay.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			close.pressed.emit())
	UI.pop(p, 1.1)
	return overlay
