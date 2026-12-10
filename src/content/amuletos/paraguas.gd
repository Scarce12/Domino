extends Amuleto


func _init() -> void:
	id = "paraguas"
	display_name = "El Paraguas"
	description = "Los Capos no pueden anular tus fichas, y contra ellos tenés 1 turno más."
	price = 7
	rarity = 1

func prevents_debuff() -> bool:
	return true


func modify_round(rs: RoundState) -> void:
	if rs.capo:
		rs.turns_left += 1
