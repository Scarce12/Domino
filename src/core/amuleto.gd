class_name Amuleto
extends RefCounted
## Clase base de los amuletos (modificadores permanentes).
## Cada amuleto concreto vive en src/content/amuletos/ y redefine solo los ganchos que usa.
##
## `ctx` contiene: "chain_before" (Chain), "placements" (Array[Placement]), "jugada" (Scoring.Jugada).

var id: String = ""
var display_name: String = ""
var description: String = ""
var price: int = 5


## Se llama después de sumar los puntos de cada ficha jugada (y su mejora).
func on_tile_scored(_result: PlayResult, _tile: Tile, _ctx: Dictionary) -> void:
	pass


## Se llama una vez por turno, después de puntuar todas las fichas.
func on_play_scored(_result: PlayResult, _ctx: Dictionary) -> void:
	pass
