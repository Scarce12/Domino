class_name Placement
extends RefCounted
## Una ficha que el jugador quiere colocar en un extremo de la cadena.

var tile: Tile
var side: int  # Chain.Side


func _init(p_tile: Tile, p_side: int) -> void:
	tile = p_tile
	side = p_side
