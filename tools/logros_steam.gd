extends SceneTree
## Arma el paquete de logros para Steamworks: un ícono de 256x256 por logro (logrado y sin lograr) y
## las planillas para la pestaña "Bulk Import/Export" con los textos en 4 idiomas.
## Uso: Godot --headless --path . --script res://tools/logros_steam.gd -- E:/Game/store/steam/logros [APP_ID]

const K := 8  # cada píxel del dibujo son 8 del ícono: 32x32 -> 256x256

## Los logros que dan un amuleto usan el dibujo de ese amuleto. Estos son los demás.
const ICONOS := {
	"primera_mesa": "ficha_de_la_suerte", "mitad": "el_puente", "ganar": "rey_de_la_mesa", "ganar_5": "el_tahur",
	"ganar_8": "domino_de_oro", "nueve": "coleccionista", "mil": "la_ola", "millon": "interes_compuesto",
	"primer_turno": "tirador", "sin_descartar": "manos_rapidas", "rico": "billetera_flaca", "cinco_amuletos": "trebol",
	"legendario": "alquimista", "tres_pactos": "la_birome", "fenix": "fenix", "devoto": "farol",
	"todos_capos": "el_patron", "todos_juegos": "contrabandista", "infinito_12": "telescopio",
}
## Columnas = idiomas de la API de Steam.
const IDIOMAS := ["english", "spanish", "latam", "brazilian"]


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0]
	var app: String = args[1] if args.size() > 1 else "APPID"
	DirAccess.make_dir_recursive_absolute(out + "/iconos")
	var textos := _tabla("res://assets/i18n/textos.csv")
	var neutro := _tabla("res://assets/i18n/neutro.csv")
	var defs := FileAccess.open("%s/%s-achievements-definitions.csv" % [out, app], FileAccess.WRITE)
	var loc := FileAccess.open("%s/%s-achievements-localization.csv" % [out, app], FileAccess.WRITE)
	defs.store_csv_line(["api_name", "setid", "permission", "spoiler", "archived",
			"progress_stat_name", "progress_stat_min", "progress_stat_max"])
	loc.store_csv_line(["api_name", "field"] + IDIOMAS)
	var faltan := 0
	for id in Logros.DEFS:
		var d: Dictionary = Logros.DEFS[id]
		var dibujo: String = d.get("amuleto", ICONOS.get(id, ""))
		_icono(dibujo, true).save_png("%s/iconos/%s_ACHIEVED.png" % [out, id])
		_icono(dibujo, false).save_png("%s/iconos/%s_UNACHIEVED.png" % [out, id])
		defs.store_csv_line([id, "", "0", "0", "0", "", "", ""])
		for campo in [["name", d["name"]], ["desc", d["desc"]]]:
			var es: String = campo[1]
			var ne: String = neutro[es][1] if neutro.has(es) else es
			if not textos.has(es):
				faltan += 1
				print("sin traducir: ", id, " ", es)
			var tr: PackedStringArray = textos.get(es, PackedStringArray([es, es, es]))
			loc.store_csv_line([id, campo[0], tr[1], ne, ne, tr[2]])
	print("logros: %d, sin traducir: %d" % [Logros.DEFS.size(), faltan])
	quit()


func _tabla(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	var t := {}
	while not f.eof_reached():
		var r := f.get_csv_line()
		if r.size() > 1:
			t[r[0]] = r
	return t


## Medalla cuadrada: marco dorado (o gris), paño y el dibujo en el medio.
func _icono(dibujo: String, logrado: bool) -> Image:
	var img := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Pal.INK)
	img.fill_rect(Rect2i(1, 1, 30, 30), Pal.GOLD)
	img.fill_rect(Rect2i(1, 1, 30, 1), Pal.GOLD_LIGHT)
	img.fill_rect(Rect2i(1, 1, 1, 30), Pal.GOLD_LIGHT)
	img.fill_rect(Rect2i(3, 3, 26, 26), Pal.INK)
	img.fill_rect(Rect2i(4, 4, 24, 24), Pal.FELT_DARK)
	var icon := Icons.get_icon(dibujo).duplicate() as Image
	icon.convert(Image.FORMAT_RGBA8)
	img.blend_rect(icon, Rect2i(0, 0, 24, 24), Vector2i(4, 4))
	if not logrado:
		for y in 32:
			for x in 32:
				var l := img.get_pixel(x, y).get_luminance() * 0.55
				img.set_pixel(x, y, Color(l, l, l))
	img.resize(32 * K, 32 * K, Image.INTERPOLATE_NEAREST)
	return img
