class_name Pal
extends RefCounted
## Paleta oficial de Dominoom (bar clandestino de los 70). Todo el arte sale de acá.

# Paño y fondo
const FELT_DEEP := Color("0f2a1f")
const FELT_DARK := Color("173d2c")
const FELT := Color("1f5039")
const FELT_LIGHT := Color("2b6a4a")
const FELT_GLOW := Color("3f8a5f")
# Madera
const WOOD_BLACK := Color("1a0f0c")
const WOOD_DARK := Color("3a2117")
const WOOD := Color("6b3d26")
const WOOD_LIGHT := Color("8f5a35")
const WOOD_SHINE := Color("b07a4a")
# Pizarra y tiza
const SLATE := Color("1b2420")
const SLATE_LIGHT := Color("26322c")
const CHALK := Color("ece8d8")
const CHALK_DIM := Color("9aa59c")
# Marfil de ficha
const IVORY := Color("f4ead2")
const IVORY_SHADE := Color("d8c8a4")
# Fichas (azul) y Mult (rojo)
const CHIPS_DARK := Color("1f4f86")
const CHIPS := Color("2f7fd6")
const CHIPS_LIGHT := Color("6fb3ff")
const MULT_DARK := Color("9e2a2b")
const MULT := Color("d6453d")
const MULT_LIGHT := Color("f07a5a")
# Dinero y neón
const GOLD_DARK := Color("8a5f12")
const GOLD := Color("e8b63a")
const GOLD_LIGHT := Color("ffe08a")
const NEON_PINK := Color("ff5fa2")
const NEON_PURPLE := Color("a35bb5")
const SMOKE := Color("5a2f6e")
const ORANGE := Color("e07b39")
const ORANGE_DARK := Color("a8461c")
# Neutros
const INK := Color("0b0a0c")
const CHARCOAL := Color("1c1b22")
const GRAY_DARK := Color("4a4a52")
const GRAY := Color("8a8a8f")
const GRAY_LIGHT := Color("cfcfd2")
const WHITE := Color("fffaf0")

## Color de los puntos según el número (como los juegos de dominó de puntos de colores).
const PIP_COLORS := {
	1: Color("2a8fbd"),
	2: Color("3c9a4a"),
	3: Color("c8412f"),
	4: Color("7b4aa8"),
	5: Color("1f4f86"),
	6: Color("d07a1c"),
	7: Color("c23f86"),
	8: Color("8a6a1c"),
	9: Color("2a2a2a"),
}

## Colores por rareza de amuleto.
const RARITY := {
	0: Color("4f8fbf"),  # común
	1: Color("3c9a4a"),  # poco común
	2: Color("d6453d"),  # raro
	3: Color("a35bb5"),  # legendario
}
const RARITY_NAMES := {0: "Común", 1: "Poco común", 2: "Raro", 3: "Legendario"}
