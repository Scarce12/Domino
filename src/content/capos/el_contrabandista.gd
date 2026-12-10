extends Capo
## El objetivo es un 50% más alto, pero ganás $5 extra.


func _init() -> void:
	id = "el_contrabandista"
	display_name = "El Contrabandista"
	description = "El objetivo es un 50% más alto, pero ganás $5 extra."


func target_factor() -> float:
	return 1.5


func modify_round(rs: RoundState) -> void:
	rs.money_earned += 5
