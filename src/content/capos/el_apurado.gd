extends Capo
## Tenés 2 turnos menos, pero 2 descartes más.


func _init() -> void:
	id = "el_apurado"
	display_name = "El Apurado"
	description = "Tenés 2 turnos menos, pero 2 descartes más."


func target_factor() -> float:
	return 0.65


func modify_round(rs: RoundState) -> void:
	rs.turns_left = maxi(1, rs.turns_left - 2)
	rs.discards_left += 2
