extends Capo
## Solo podés jugar 2 fichas por turno.


func _init() -> void:
	id = "el_manco"
	display_name = "El Manco"
	description = "Solo podés jugar 2 fichas por turno (pero tenés 1 turno más)."


func modify_round(rs: RoundState) -> void:
	rs.max_tiles = mini(rs.max_tiles, 2)
	rs.turns_left += 1


func target_factor() -> float:
	return 0.85
