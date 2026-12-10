extends Control
## Pantalla de prueba de la fase 0: reparte una mano desde un pozo con semilla.
## Espacio = repartir con otra semilla. La pantalla de juego real llega en la fase 1.

const COLOR_FELT := Color("1f4a36")

var _seed_counter := 1
var _hand_box: HBoxContainer
var _info: Label


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = COLOR_FELT
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = "DOMINÓ (provisorio) · Fase 0"
	title.position = Vector2(16, 12)
	add_child(title)

	_info = Label.new()
	_info.position = Vector2(16, 36)
	_info.add_theme_font_size_override("font_size", 10)
	add_child(_info)

	_hand_box = HBoxContainer.new()
	_hand_box.add_theme_constant_override("separation", 6)
	_hand_box.position = Vector2(16, 290)
	add_child(_hand_box)

	_deal()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_seed_counter += 1
		_deal()


func _deal() -> void:
	var seed_text := "SEMILLA-%d" % _seed_counter
	var rng := RunRng.new(seed_text).stream("pozo")
	var round_state := RoundState.new(Pozo.standard_set(6), rng, 300)
	for child in _hand_box.get_children():
		child.queue_free()
	for t in round_state.hand:
		_hand_box.add_child(TileView.new(t))
	_info.text = "Semilla: %s · Pozo: %d fichas · Objetivo: %d\nEspacio: repartir otra mano" % [
		seed_text, round_state.pozo.size(), round_state.target]
