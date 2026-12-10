extends Capo
## Jugás con 2 fichas menos en la mano.


func _init() -> void:
	id = "el_tahur"
	display_name = "El Tahúr"
	description = "Jugás con 2 fichas menos en la mano."


func modify_round(rs: RoundState) -> void:
	rs.hand_size = maxi(3, rs.hand_size - 2)


func target_factor() -> float:
	return 0.9
