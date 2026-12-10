class_name UI
extends RefCounted
## Paleta y fábricas de controles con estilo (placeholder de la fase 1; el arte final llega en la fase 2).

const FELT := Color("1f4a36")
const FELT_DARK := Color("173a2a")
const PANEL := Color("122019")
const PANEL_LIGHT := Color("1e3328")
const TEXT := Color("f1e6cf")
const MUTED := Color("93a89b")
const CHIPS := Color("2f7fd6")
const MULT := Color("d6453d")
const MONEY := Color("e8b63a")
const ACCENT := Color("ffcf4a")
const ORANGE := Color("e07b39")
const GRAY := Color("5b6b62")


static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 10
	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", Color(TEXT, 0.4))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	_style_button_theme(t, GRAY)
	var tip := box(PANEL, 3, ACCENT)
	tip.content_margin_left = 4
	tip.content_margin_right = 4
	tip.content_margin_top = 2
	tip.content_margin_bottom = 2
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font_size("font_size", "TooltipLabel", 8)
	return t


static func _style_button_theme(t: Theme, color: Color) -> void:
	t.set_stylebox("normal", "Button", _button_box(color))
	t.set_stylebox("hover", "Button", _button_box(color.lightened(0.15)))
	t.set_stylebox("pressed", "Button", _button_box(color.darkened(0.2)))
	t.set_stylebox("disabled", "Button", _button_box(color.darkened(0.5)))


static func _button_box(color: Color) -> StyleBoxFlat:
	var b := box(color, 3)
	b.content_margin_left = 8
	b.content_margin_right = 8
	b.content_margin_top = 3
	b.content_margin_bottom = 3
	b.shadow_color = Color(0, 0, 0, 0.35)
	b.shadow_offset = Vector2(0, 2)
	b.shadow_size = 0
	return b


static func box(color: Color, radius: int = 3, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(radius)
	if border.a > 0:
		b.set_border_width_all(1)
		b.border_color = border
	return b


static func label(text: String, font_size: int = 10, color: Color = TEXT,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, color: Color = GRAY) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_stylebox_override("normal", _button_box(color))
	b.add_theme_stylebox_override("hover", _button_box(color.lightened(0.15)))
	b.add_theme_stylebox_override("pressed", _button_box(color.darkened(0.2)))
	b.add_theme_stylebox_override("disabled", _button_box(color.darkened(0.55)))
	b.focus_mode = Control.FOCUS_NONE
	return b


static func panel(color: Color = PANEL, margin: int = 6, border: Color = Color.TRANSPARENT) -> PanelContainer:
	var p := PanelContainer.new()
	var b := box(color, 4, border)
	b.set_content_margin_all(margin)
	p.add_theme_stylebox_override("panel", b)
	return p


## Rebote de escala (juice básico).
static func pop(node: Control, strength: float = 1.25) -> void:
	node.pivot_offset = node.size / 2.0
	var tw := node.create_tween()
	node.scale = Vector2.ONE * strength
	tw.tween_property(node, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Texto flotante que sube y se desvanece.
static func float_text(parent: Control, text: String, global_pos: Vector2, color: Color,
		font_size: int = 10) -> void:
	var l := label(text, font_size, color, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 3)
	parent.add_child(l)
	l.reset_size()
	l.global_position = global_pos - l.size / 2.0
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 16, 0.6).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.25)
	tw.chain().tween_callback(l.queue_free)


static func money_text(amount: int) -> String:
	return "$%d" % amount


static func format_number(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
