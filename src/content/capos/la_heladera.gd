extends Capo
## Cada jugada te congela 1 descarte.


func _init() -> void:
	id = "la_heladera"
	display_name = "La Heladera"
	description = "Cada jugada te congela 1 descarte."


func on_played(_result: PlayResult, rs: RoundState) -> void:
	rs.discards_left = maxi(0, rs.discards_left - 1)
