extends Capo
## Perdés $1 por cada ficha que jugás.


func _init() -> void:
	id = "el_cobrador"
	display_name = "El Cobrador"
	description = "Perdés $1 por cada ficha que jugás."


func on_played(result: PlayResult, rs: RoundState) -> void:
	rs.money_earned -= (result.ctx["placements"] as Array).size()
