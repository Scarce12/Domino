extends Capo
## Tenés un turno menos.


func _init() -> void:
	id = "el_avaro"
	display_name = "El Avaro"
	description = "Tenés un turno menos."


func modify_round(rs: RoundState) -> void:
	rs.turns_left = maxi(1, rs.turns_left - 1)


func target_factor() -> float:
	return 0.85
