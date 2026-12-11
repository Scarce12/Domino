class_name Capo
extends RefCounted
## Clase base de los Capos: el tercer rival de cada mesa, con una regla que rompe tu estrategia.
## Cada Capo concreto vive en src/content/capos/.

var id: String = ""
var display_name: String = ""
var description: String = ""


## Ajuste del objetivo para Capos cuya regla pega más fuerte (calibrado con tools/simulate.gd).
func target_factor() -> float:
	return 1.0


## Al empezar la ronda (turnos, mano, fichas por turno...).
func modify_round(_rs: RoundState) -> void:
	pass


## Las fichas "anuladas" se colocan pero no suman nada ni activan efectos.
func is_debuffed(_tile: Tile) -> bool:
	return false


## Lados donde se permite jugar.
func allowed_sides() -> Array[int]:
	return [Chain.Side.LEFT, Chain.Side.RIGHT]


## Devuelve "" si la jugada está permitida, o el motivo si no.
func validate(_placements: Array[Placement], _jugada: int, _rs: RoundState) -> String:
	return ""


## Modifica la base de la jugada (después de Fichas y Mult base).
func modify_base(_result: PlayResult) -> void:
	pass


## Después de una jugada confirmada.
func on_played(_result: PlayResult, _rs: RoundState) -> void:
	pass


## Si es true, las mejoras de las fichas (oro, cristal, fuego, piedra) no hacen efecto.
func blocks_enhancements() -> bool:
	return false


## Factor sobre los puntos que suma cada ficha.
func tile_chip_factor() -> float:
	return 1.0


## Acción "con las manos" al empezar cada turno (antes de que elijas): roba, cambia, da vuelta
## o traba fichas, o mete mano en la mesa. Modifica `rs` y devuelve qué hizo para que la pantalla
## lo anime: {"kind": "...", "tiles": [...], ...}. Vacío si no hace nada.
func act(_rs: RoundState) -> Dictionary:
	return {}
