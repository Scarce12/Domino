extends Amuleto
## Al ganar una ronda, +$2 por cada descarte sin usar.


func _init() -> void:
	id = "ahorrista"
	display_name = "El Ahorrista"
	description = "Al ganar una ronda, +$2 por cada descarte sin usar."
	price = 6
	rarity = 1


func cash_out_lines(rs: RoundState) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if rs.discards_left > 0:
		lines.append({"label": Lang.t("%s (%d descartes)") % [display_name, rs.discards_left], "amount": 2 * rs.discards_left})
	return lines
