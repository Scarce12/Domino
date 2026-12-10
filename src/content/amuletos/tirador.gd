extends Amuleto
## +1 descarte en cada ronda.


func _init() -> void:
	id = "tirador"
	display_name = "El Tirador"
	description = "+1 descarte en cada ronda."
	price = 5
	rarity = 0


func modify_round(rs: RoundState) -> void:
	rs.discards_left += 1
