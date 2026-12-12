class_name Demo
extends RefCounted
## Modo demo (para Steam Next Fest): se activa exportando con la característica "demo"
## (export_presets.cfg -> preset "Windows Demo" -> custom_features="demo").

static var ENABLED: bool = OS.has_feature("demo")
## Mesas jugables en la demo.
const MESAS := 2
const STORE_URL := "https://store.steampowered.com/"
const PITCH := [
	"El juego completo tiene 8 mesas, 110 amuletos,",
	"34 Capos, 32 estampitas, pactos, juegos y modo infinito.",
	"Si te gustó, agregalo a tu lista de deseados: nos ayuda un montón.",
]
