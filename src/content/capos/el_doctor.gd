extends Capo
## -1 Mult base por cada ficha jugada (mínimo 1).


func _init() -> void:
	id = "el_doctor"
	display_name = "El Doctor"
	description = "-1 Mult base por cada ficha jugada (mínimo 1)."


func modify_base(result: PlayResult) -> void:
	var n: int = (result.ctx["placements"] as Array).size()
	var cut := mini(n, int(result.mult) - 1)
	if cut > 0:
		result.add_mult(display_name, -cut)
