extends Amuleto
## x4 Mult, pero -1 descarte y -1 ficha en la mano en cada ronda.


func _init() -> void:
	id = "el_diablo"
	display_name = "El Diablo"
	description = "x4 Mult, pero -1 descarte y -1 ficha en la mano en cada ronda."
	price = 10
	rarity = 3


func modify_round(rs: RoundState) -> void:
	rs.discards_left = maxi(0, rs.discards_left - 1)
	rs.hand_size = maxi(3, rs.hand_size - 1)


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	result.times_mult(display_name, 4.0)
