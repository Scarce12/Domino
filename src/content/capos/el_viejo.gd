extends Capo
## Jugás con 1 ficha menos en la mano y 1 descarte menos.


func _init() -> void:
	id = "el_viejo"
	display_name = "El Viejo"
	description = "Jugás con 1 ficha menos en la mano y 1 descarte menos."


func modify_round(rs: RoundState) -> void:
	rs.hand_size = maxi(3, rs.hand_size - 1)
	rs.discards_left = maxi(0, rs.discards_left - 1)
