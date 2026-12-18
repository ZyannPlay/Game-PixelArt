class_name BotonPixel
extends Control
## Botón pixelado pequeño para la interfaz del combate: icono y/o texto,
## recarga (se oscurece de arriba abajo y muestra los segundos), modo "activo" y
## aviso de "lista" parpadeando. `ayuda` es el texto que la interfaz enseña al pasar el ratón.

signal presionado

const COLOR_FONDO := Color(0.1, 0.1, 0.18, 0.85)
const COLOR_BORDE := Color(0.45, 0.45, 0.6)
const COLOR_BORDE_HOVER := Color(0.85, 0.85, 1.0)
const COLOR_ACTIVO := Color("ffd84a")

var icono: Texture2D
var texto := ""
var color_texto := Color.WHITE
var ayuda := ""
var activo := false
## Fracción de recarga que falta (0 = lista) y segundos restantes.
var recarga := 0.0
var segundos := 0.0
## false = se dibuja apagado (por ejemplo, golpe sin enemigo delante).
var disponible := true
## Parpadea el borde cuando está lista para usarse.
var avisar_lista := false
var encima := false
## Triangulito a la derecha para botones que abren un menú: 1 arriba, -1 abajo, 0 nada.
var flecha := 0
var alinear_izquierda := false

var _presionado := false
var _rechazo := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(func(): encima = true)
	mouse_exited.connect(func():
		encima = false
		_presionado = false)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		accept_event()  # que no empiece a arrastrar la ventana
		if evento.pressed:
			_presionado = true
		elif _presionado:
			_presionado = false
			presionado.emit()


## Pequeña sacudida roja: "ahora no se puede".
func rechazar() -> void:
	_rechazo = 0.3


func _process(delta: float) -> void:
	_rechazo = maxf(0.0, _rechazo - delta)
	queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var desplaz := Vector2(0, 1) if _presionado else Vector2.ZERO
	if _rechazo > 0.0:
		desplaz.x = 1.0 if int(_rechazo * 30) % 2 == 0 else -1.0
	r.position += desplaz
	# Fondo con esquinas recortadas.
	var borde := COLOR_BORDE_HOVER if encima else COLOR_BORDE
	if activo:
		borde = COLOR_ACTIVO
	if avisar_lista and recarga <= 0.0 and disponible and int(Time.get_ticks_msec() / 350) % 2 == 0:
		borde = COLOR_ACTIVO
	if _rechazo > 0.0:
		borde = Color("ff6b6b")
	BotonPixel.marco(self, r, COLOR_FONDO, borde)

	var modulado := Color.WHITE if disponible else Color(1, 1, 1, 0.35)
	var ancho_contenido := 0
	if icono:
		ancho_contenido += icono.get_width()
	if not texto.is_empty():
		ancho_contenido += TextoPixel.ancho(texto) + (2 if icono else 0)
	var x := roundf(r.position.x + (r.size.x - ancho_contenido - (6 if flecha != 0 else 0)) / 2.0)
	if alinear_izquierda:
		x = r.position.x + 3
	if icono:
		var y := roundf(r.position.y + (r.size.y - icono.get_height()) / 2.0)
		draw_texture(icono, Vector2(x, y), modulado)
		x += icono.get_width() + 2
	if not texto.is_empty():
		var c := color_texto
		c.a *= modulado.a
		TextoPixel.dibujar(self, Vector2(x, roundf(r.position.y + (r.size.y - TextoPixel.ALTO) / 2.0)), texto, c)

	if flecha != 0:
		var fx := r.end.x - 6
		var fy := roundf(r.position.y + r.size.y / 2.0)
		var c := COLOR_ACTIVO if activo else COLOR_BORDE_HOVER
		for i in 3:
			var y := fy - 1 + i if flecha > 0 else fy + 1 - i
			draw_rect(Rect2(fx + 2 - i, y, 1 + i * 2, 1), c)

	if recarga > 0.0:
		var interior := r.grow(-1)
		var alto := ceilf(interior.size.y * recarga)
		draw_rect(Rect2(interior.position, Vector2(interior.size.x, alto)), Color(0.05, 0.05, 0.1, 0.7))
		var s := str(ceili(segundos))
		TextoPixel.dibujar_centrado(self, r.position.x + r.size.x / 2.0, r.position.y + r.size.y / 2.0 - 2, s)


## Panel con esquinas recortadas y borde de 1 px. También lo usa la interfaz.
static func marco(lienzo: CanvasItem, r: Rect2, fondo: Color, borde: Color) -> void:
	r = Rect2(r.position.round(), r.size.round())
	lienzo.draw_rect(r.grow(-1), fondo)
	var x0 := r.position.x
	var y0 := r.position.y
	var x1 := r.end.x - 1
	var y1 := r.end.y - 1
	lienzo.draw_rect(Rect2(x0 + 1, y0, r.size.x - 2, 1), borde)
	lienzo.draw_rect(Rect2(x0 + 1, y1, r.size.x - 2, 1), borde)
	lienzo.draw_rect(Rect2(x0, y0 + 1, 1, r.size.y - 2), borde)
	lienzo.draw_rect(Rect2(x1, y0 + 1, 1, r.size.y - 2), borde)
