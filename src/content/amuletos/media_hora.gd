extends Amuleto


func _init() -> void:
	id = "media_hora"
	display_name = "Media Hora"
	description = "Al ganar una ronda, +$3."
	price = 5
	rarity = 0

func cash_out_lines(_rs: RoundState) -> Array[Dictionary]:
	var lines: Array[Dictionary] = [{"label": display_name, "amount": 3}]
	return lines
