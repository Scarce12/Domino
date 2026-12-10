extends Capo
## No podés repetir el mismo tipo de jugada.


func _init() -> void:
	id = "el_rencoroso"
	display_name = "El Rencoroso"
	description = "No podés repetir el mismo tipo de jugada."


func validate(_placements: Array[Placement], jugada: int, rs: RoundState) -> String:
	if rs.jugadas_played.has(jugada):
		return Lang.t("%s no deja repetir %s.") % [display_name, Scoring.NAMES[jugada]]
	return ""
