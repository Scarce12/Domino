extends Capo


func _init() -> void:
	id = "el_comisario"
	display_name = "El Comisario"
	description = "No podés descartar."

func modify_round(rs: RoundState) -> void:
	rs.discards_left = 0


func target_factor() -> float:
	return 0.9
