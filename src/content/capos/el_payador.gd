extends Capo
## Solo podés jugar 1 ficha por turno (pero tenés 3 turnos más).


func _init() -> void:
	id = "el_payador"
	display_name = "El Payador"
	description = "Solo podés jugar 1 ficha por turno (pero tenés 3 turnos más)."


func target_factor() -> float:
	return 0.7


func modify_round(rs: RoundState) -> void:
	rs.max_tiles = 1
	rs.turns_left += 3
