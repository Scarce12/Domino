extends Capo


func _init() -> void:
	id = "el_patron"
	display_name = "El Patrón"
	description = "El objetivo es un 30% más alto."

func modify_round(rs: RoundState) -> void:
	rs.target = int(round(rs.target * 1.3))
