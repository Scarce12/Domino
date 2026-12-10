extends Amuleto


func _init() -> void:
	id = "la_yapa"
	display_name = "La Yapa"
	description = "+1 ficha por turno y +1 ficha en la mano."
	price = 9
	rarity = 2

func modify_round(rs: RoundState) -> void:
	rs.max_tiles += 1
	rs.hand_size += 1
