extends Amuleto
## Al ganar una ronda en 2 turnos o menos, +$3.


func _init() -> void:
	id = "la_propina"
	display_name = "La Propina"
	description = "Al ganar una ronda en 2 turnos o menos, +$3."
	price = 4
	rarity = 0


func cash_out_lines(rs: RoundState) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if rs.jugadas_played.size() <= 2:
		lines.append({"label": display_name, "amount": 3})
	return lines
