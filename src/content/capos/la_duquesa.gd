extends Capo


func _init() -> void:
	id = "la_duquesa"
	display_name = "La Duquesa"
	description = "Tenés que jugar al menos 2 fichas por turno."

func validate(placements: Array[Placement], _jugada: int, _rs: RoundState) -> String:
	if placements.size() < 2:
		return Lang.t("%s exige jugar al menos 2 fichas.") % display_name
	return ""
