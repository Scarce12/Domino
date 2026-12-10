class_name Fx
extends RefCounted
## Efectos visuales: chispas, textos flotantes y temblor de pantalla.

## Nodo que tiembla (lo registra main.gd).
static var shaker: Node = null


static func shake(strength: float = 3.0, duration: float = 0.25) -> void:
	if Settings.screen_shake and shaker and is_instance_valid(shaker):
		shaker.call("shake", strength, duration)


## Explosión de chispas cuadradas de pixel art.
static func burst(parent: Node, global_pos: Vector2, color: Color, amount: int = 12, speed: float = 70.0) -> void:
	var p := CPUParticles2D.new()
	p.texture = PixelArt.spark_texture()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = amount
	p.lifetime = 0.55
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 160)
	p.damping_min = 20.0
	p.damping_max = 40.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 1.0
	var grad := Gradient.new()
	grad.set_color(0, color.lightened(0.3))
	grad.set_color(1, Color(color, 0.0))
	p.color_ramp = grad
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(p)
	p.global_position = global_pos
	p.emitting = true
	p.finished.connect(p.queue_free)


## Texto flotante que sube y se desvanece.
static func float_text(parent: Control, text: String, global_pos: Vector2, color: Color,
		size: int = UI.SMALL, rise: float = 18.0) -> Label:
	var l := UI.label(text, size, color, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_color_override("font_outline_color", Pal.INK)
	l.add_theme_constant_override("outline_size", 4 if size >= UI.BIG else 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	l.reset_size()
	l.global_position = (global_pos - l.size / 2.0).round()
	l.pivot_offset = l.size / 2.0
	l.scale = Vector2(1.4, 1.4)
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "scale", Vector2.ONE, Settings.t(0.15)).set_trans(Tween.TRANS_BACK)
	tw.tween_property(l, "position:y", l.position.y - rise, Settings.t(0.7)).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, Settings.t(0.35)).set_delay(Settings.t(0.45))
	tw.chain().tween_callback(l.queue_free)
	return l
