class_name AmuletoBar
extends HBoxContainer
## Las ranuras de amuletos de la run. En la tienda, hacer clic en uno lo vende.

signal amuleto_clicked(index: int)

const SLOT_SIZE := Vector2(86, 34)

var run: RunState
var sell_mode := false
var _slots: Array[PanelContainer] = []


func setup(p_run: RunState, p_sell_mode: bool = false) -> AmuletoBar:
	run = p_run
	sell_mode = p_sell_mode
	add_theme_constant_override("separation", 4)
	refresh()
	return self


func refresh() -> void:
	for c in get_children():
		c.queue_free()
	_slots.clear()
	for i in RunState.MAX_AMULETOS:
		var has := i < run.amuletos.size()
		var slot := UI.panel(UI.PANEL_LIGHT if has else UI.FELT_DARK, 3,
				UI.ACCENT.darkened(0.3) if has else Color.TRANSPARENT)
		slot.custom_minimum_size = SLOT_SIZE
		if has:
			var am := run.amuletos[i]
			var l := UI.label(am.display_name, 8, UI.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(l)
			slot.tooltip_text = am.description
			if sell_mode:
				slot.tooltip_text += "\nClic para vender por %s" % UI.money_text(Shop.sell_value(am))
				slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var idx := i
			slot.gui_input.connect(func(e):
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					amuleto_clicked.emit(idx))
		else:
			var l := UI.label("vacío", 8, UI.MUTED.darkened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			slot.add_child(l)
		add_child(slot)
		_slots.append(slot)


## Destella el amuleto que acaba de activarse.
func flash(display_name: String) -> void:
	for i in run.amuletos.size():
		if run.amuletos[i].display_name == display_name and i < _slots.size():
			var slot := _slots[i]
			slot.modulate = Color(1.6, 1.6, 1.2)
			slot.create_tween().tween_property(slot, "modulate", Color.WHITE, 0.35)
			UI.pop(slot, 1.15)
			return
