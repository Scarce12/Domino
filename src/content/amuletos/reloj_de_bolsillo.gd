extends Amuleto


func _init() -> void:
	id = "reloj_de_bolsillo"
	display_name = "Reloj de Bolsillo"
	description = "+1 turno en cada ronda."
	price = 8
	rarity = 1

func modify_round(rs: RoundState) -> void:
	rs.turns_left += 1
