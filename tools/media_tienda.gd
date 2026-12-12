extends SceneTree
## Arranque de tools/media_director.gd (capturas y tráiler de la tienda). Se carga recién con el juego
## en marcha porque usa clases que dependen de los autoloads.
## No se corre a mano: lo llama tools/media_tienda.ps1 (ventana de 1920x1080 y perfil aparte).
## Uso: ... --script res://tools/media_tienda.gd -- <capturas|trailer> <idioma> <carpeta>


func _initialize() -> void:
	(func(): root.add_child(load("res://tools/media_director.gd").new())).call_deferred()
