extends SceneTree
## Simulación rápida del combate, sin ventana, para revisar el equilibrio y buscar errores.
## Uso (desde la raíz del repo):
##   godot --headless --path . -s herramientas/simular.gd -- --sin-guardado [--minutos=20] [--sin-ascenso] [--sin-descenso]
## Imprime cada anuncio (pisos, jefes, derrotas) con el minuto de juego en que ocurrió.

var _minutos := 20.0
var _t := 0.0
var _director: Node


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--minutos="):
			_minutos = float(arg.get_slice("=", 1))
	Engine.time_scale = 16.0
	Engine.physics_ticks_per_second = 60
	var escena: PackedScene = load("res://escenas/main.tscn")
	root.add_child.call_deferred(escena.instantiate())


func _process(delta: float) -> bool:
	_t += delta
	if _director == null:
		_director = root.get_node_or_null("Mundo/Combate")
		if _director:
			var progreso := root.get_node("Progreso")
			var args := OS.get_cmdline_user_args()
			progreso.subir_al_ganar = not "--sin-ascenso" in args
			progreso.bajar_al_perder = not "--sin-descenso" in args
			_director.anuncio.connect(func(titulo: String, sub: String, _c: Color):
				print("[%5.1f min] nv %2d  %-22s %s" % [_t / 60.0, progreso.nivel, titulo, sub]))
	return _t >= _minutos * 60.0
