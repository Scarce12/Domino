class_name Moves
extends RefCounted
## Genera todas las jugadas legales de una mano (secuencias de 1..max_tiles fichas).


static func enumerate(chain: Chain, hand: Array[Tile], max_tiles: int,
		allowed_sides: Array[int] = [Chain.Side.LEFT, Chain.Side.RIGHT]) -> Array:
	var out: Array = []
	var current: Array[Placement] = []
	_recurse(chain, hand, current, max_tiles, allowed_sides, out)
	return out


static func _recurse(chain: Chain, remaining: Array[Tile], current: Array[Placement],
		max_tiles: int, allowed_sides: Array[int], out: Array) -> void:
	var sides: Array[int] = allowed_sides
	# Con la mesa vacía o los extremos iguales, ambos lados dan el mismo resultado: probamos uno.
	if (chain.is_empty() or chain.left_end == chain.right_end) and allowed_sides.has(Chain.Side.RIGHT):
		sides = [Chain.Side.RIGHT]
	for tile in remaining:
		for side in sides:
			if not chain.can_place(tile, side):
				continue
			var next_chain := chain.clone()
			next_chain.place(tile, side)
			var seq: Array[Placement] = current.duplicate()
			seq.append(Placement.new(tile, side))
			out.append(seq)
			if seq.size() < max_tiles:
				var rest: Array[Tile] = remaining.duplicate()
				rest.erase(tile)
				_recurse(next_chain, rest, seq, max_tiles, allowed_sides, out)
