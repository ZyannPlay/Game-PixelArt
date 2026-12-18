extends Node
## Autoload "Ventana": controla los dos modos de la ventana del juego.
##  - Modo mini: pequeña, sin bordes, siempre encima y anclada a una esquina de la pantalla.
##  - Modo completo: pantalla completa normal.
## Atajos: F11 alterna, Esc vuelve a mini. En modo mini, arrastra con el clic izquierdo para moverla.

signal modo_cambiado(es_mini: bool)

enum Esquina { ABAJO_DERECHA, ABAJO_IZQUIERDA, ARRIBA_DERECHA, ARRIBA_IZQUIERDA }

## SUPOSICIÓN: la ventana mini va abajo a la derecha, a 480x270 (el doble de la resolución interna 240x135).
const TAMANO_MINI := Vector2i(480, 270)
const MARGEN := 16
const ESQUINA := Esquina.ABAJO_DERECHA
## En modo mini el juego corre a 30 FPS para gastar menos mientras trabajas en otra cosa.
const FPS_MINI := 30
const FPS_COMPLETO := 60

var es_mini := true
## Última posición de la ventana mini (null = usar la esquina).
var _posicion_mini: Variant = null


func _ready() -> void:
	poner_mini.call_deferred()


func alternar() -> void:
	if es_mini:
		poner_completo()
	else:
		poner_mini()


func poner_mini() -> void:
	es_mini = true
	var ventana := get_window()
	ventana.mode = Window.MODE_WINDOWED
	ventana.borderless = true
	ventana.always_on_top = true
	ventana.size = TAMANO_MINI
	ventana.position = _posicion_mini if _posicion_mini != null else _posicion_esquina()
	Engine.max_fps = FPS_MINI
	modo_cambiado.emit(true)


func poner_completo() -> void:
	var ventana := get_window()
	if es_mini:
		_posicion_mini = ventana.position
	es_mini = false
	ventana.always_on_top = false
	ventana.borderless = false
	ventana.mode = Window.MODE_FULLSCREEN
	Engine.max_fps = FPS_COMPLETO
	modo_cambiado.emit(false)


func _posicion_esquina() -> Vector2i:
	var ventana := get_window()
	# Área útil de la pantalla actual (sin la barra de tareas).
	var area := DisplayServer.screen_get_usable_rect(ventana.current_screen)
	var x := area.position.x + MARGEN
	var y := area.position.y + MARGEN
	if ESQUINA == Esquina.ABAJO_DERECHA or ESQUINA == Esquina.ARRIBA_DERECHA:
		x = area.end.x - TAMANO_MINI.x - MARGEN
	if ESQUINA == Esquina.ABAJO_DERECHA or ESQUINA == Esquina.ABAJO_IZQUIERDA:
		y = area.end.y - TAMANO_MINI.y - MARGEN
	return Vector2i(x, y)


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if evento.keycode == KEY_F11:
			alternar()
		elif evento.keycode == KEY_ESCAPE and not es_mini:
			poner_mini()
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		if es_mini:
			# Arrastre nativo del sistema (Godot 4.4+): la ventana no tiene barra de título.
			# Al pasar a pantalla completa se guarda dónde quedó, para volver ahí.
			DisplayServer.window_start_drag()
