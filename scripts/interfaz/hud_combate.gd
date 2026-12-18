extends Control
## Interfaz del combate, pensada para verse bien en la ventana mini (240x135):
##  - Arriba a la izquierda: mapa, piso y una fila de puntos con las hordas (el rojo es el jefe).
##  - Arriba al centro: barra grande del jefe cuando aparece.
##  - Abajo a la izquierda: las habilidades (teclas 1 y 2), Auto/Manual (tecla A)
##    y el menú desplegable "Pisos" (tecla S) con Ascenso y Descenso.
##  - Abajo a la derecha: oro, nivel y experiencia.
##  - En el centro: anuncios ("Piso 3", "Jefe!", "Derrota"...).

const ICONO_MONEDA := preload("res://assets/moneda.png")
const ICONO_SUBIR := preload("res://assets/icono_subir.png")
const ICONO_REPETIR := preload("res://assets/icono_repetir.png")
const CASILLA_SI := preload("res://assets/casilla_si.png")
const CASILLA_NO := preload("res://assets/casilla_no.png")
const COLOR_PANEL := Color(0.1, 0.1, 0.18, 0.78)
const COLOR_BORDE_PANEL := Color(0.3, 0.3, 0.45, 0.9)
const COLOR_GRIS := Color(0.62, 0.62, 0.75)
const COLOR_ORO := Color("f2c14e")
const COLOR_EXP := Color("6fb7ff")
const COLOR_JEFE := Color("c070ff")

@export var director_path: NodePath

var director: Node
var _botones_habilidad: Array[BotonPixel] = []
var _boton_auto: BotonPixel
var _boton_pisos: BotonPixel
var _menu_pisos: Control
var _opcion_ascenso: BotonPixel
var _opcion_descenso: BotonPixel
var _fundido: ColorRect

# Anuncio actual.
var _anuncio_titulo := ""
var _anuncio_sub := ""
var _anuncio_color := Color.WHITE
var _anuncio_t := 99.0
const ANUNCIO_DURACION := 2.2


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	director = get_node(director_path)
	director.anuncio.connect(_al_anuncio)
	director.fundido.connect(_al_fundido)

	var habs: Array[DatosHabilidad] = Progreso.clase.habilidades
	for i in habs.size():
		var b := BotonPixel.new()
		b.icono = habs[i].icono
		b.position = Vector2(4 + i * 19, 117)
		b.size = Vector2(16, 16)
		b.presionado.connect(_pedir_habilidad.bind(i))
		add_child(b)
		_botones_habilidad.append(b)

	var x_toggles := 4 + habs.size() * 19 + 1
	_boton_auto = BotonPixel.new()
	_boton_auto.position = Vector2(x_toggles, 117)
	_boton_auto.size = Vector2(40, 8)
	_boton_auto.presionado.connect(_alternar_auto)
	add_child(_boton_auto)

	_boton_pisos = BotonPixel.new()
	_boton_pisos.position = Vector2(x_toggles, 125)
	_boton_pisos.size = Vector2(40, 8)
	_boton_pisos.texto = "Pisos"
	_boton_pisos.presionado.connect(_alternar_menu_pisos)
	add_child(_boton_pisos)
	_crear_menu_pisos()

	_fundido = ColorRect.new()
	_fundido.color = Color(0.04, 0.04, 0.08, 0.0)
	_fundido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fundido.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fundido)


func _unhandled_input(evento: InputEvent) -> void:
	if not (evento is InputEventKey and evento.pressed and not evento.echo):
		return
	match evento.keycode:
		KEY_1, KEY_KP_1:
			_pedir_habilidad(0)
		KEY_2, KEY_KP_2:
			_pedir_habilidad(1)
		KEY_A:
			_alternar_auto()
		KEY_S:
			_alternar_menu_pisos()
		_:
			return
	get_viewport().set_input_as_handled()


func _pedir_habilidad(indice: int) -> void:
	if indice >= _botones_habilidad.size():
		return
	if not director.pedir_habilidad(indice):
		_botones_habilidad[indice].rechazar()


func _alternar_auto() -> void:
	Progreso.habilidades_auto = not Progreso.habilidades_auto


# --- Menú desplegable de pisos ----------------------------------------------------------

func _crear_menu_pisos() -> void:
	# Se abre hacia arriba, encima del botón "Pisos".
	_menu_pisos = Control.new()
	_menu_pisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_pisos.position = Vector2(_boton_pisos.position.x, 114 - 26)
	_menu_pisos.size = Vector2(66, 25)
	_menu_pisos.visible = false
	_menu_pisos.draw.connect(func():
		BotonPixel.marco(_menu_pisos, Rect2(Vector2.ZERO, _menu_pisos.size), Color(0.08, 0.08, 0.14, 0.95), COLOR_BORDE_PANEL))
	add_child(_menu_pisos)
	_opcion_ascenso = _crear_opcion("Ascenso", 3, func(): Progreso.subir_al_ganar = not Progreso.subir_al_ganar)
	_opcion_descenso = _crear_opcion("Descenso", 13, func(): Progreso.bajar_al_perder = not Progreso.bajar_al_perder)


func _crear_opcion(texto: String, y: int, al_pulsar: Callable) -> BotonPixel:
	var b := BotonPixel.new()
	b.texto = texto
	b.position = Vector2(3, y)
	b.size = Vector2(60, 9)
	b.alinear_izquierda = true
	b.presionado.connect(al_pulsar)
	_menu_pisos.add_child(b)
	return b


func _alternar_menu_pisos() -> void:
	_menu_pisos.visible = not _menu_pisos.visible


## Cierra el menú al hacer clic fuera de él.
func _input(evento: InputEvent) -> void:
	if not _menu_pisos.visible:
		return
	if evento is InputEventMouseButton and evento.pressed:
		var p := get_local_mouse_position()
		var dentro := Rect2(_menu_pisos.position, _menu_pisos.size).has_point(p) \
			or Rect2(_boton_pisos.position, _boton_pisos.size).has_point(p)
		if not dentro:
			_menu_pisos.visible = false


func _al_anuncio(titulo: String, sub: String, color: Color) -> void:
	_anuncio_titulo = titulo
	_anuncio_sub = sub
	_anuncio_color = color
	_anuncio_t = 0.0


func _al_fundido(duracion: float) -> void:
	var t := create_tween()
	t.tween_property(_fundido, "color:a", 1.0, duracion * 0.4)
	t.tween_interval(duracion * 0.2)
	t.tween_property(_fundido, "color:a", 0.0, duracion * 0.4)


func _process(delta: float) -> void:
	_anuncio_t += delta
	_actualizar_botones()
	queue_redraw()


func _actualizar_botones() -> void:
	var habs: Array[DatosHabilidad] = Progreso.clase.habilidades
	var auto: bool = Progreso.habilidades_auto
	for i in _botones_habilidad.size():
		var b := _botones_habilidad[i]
		var hab := habs[i]
		b.recarga = director.fraccion_recarga(hab)
		b.segundos = director.recargas.get(hab.id, 0.0)
		b.disponible = b.recarga > 0.0 or director.puede_usar(hab)
		b.avisar_lista = not auto
		b.ayuda = "%s (tecla %d)\n%s\nRecarga: %ds" % [hab.nombre, i + 1, hab.descripcion, roundi(hab.recarga)]
	_boton_auto.texto = "Auto" if auto else "Manual"
	_boton_auto.activo = auto
	_boton_auto.color_texto = Color("ffd84a") if auto else Color.WHITE
	_boton_auto.ayuda = ("Habilidades: AUTO\nEl juego las lanza solo" if auto
		else "Habilidades: MANUAL\nTu eliges cuando, teclas 1 y 2") + "\nCambiar: tecla A"
	var subir: bool = Progreso.subir_al_ganar
	var bajar: bool = Progreso.bajar_al_perder
	_boton_pisos.icono = ICONO_SUBIR if subir else ICONO_REPETIR
	_boton_pisos.activo = _menu_pisos.visible
	_boton_pisos.flecha = -1 if _menu_pisos.visible else 1
	_boton_pisos.ayuda = "" if _menu_pisos.visible else "Opciones de pisos\n%s\n%s\nAbrir: tecla S" % [
		"Al ganar: subes" if subir else "Al ganar: repites",
		"Al perder: bajas" if bajar else "Al perder: reintentas"]
	_opcion_ascenso.icono = CASILLA_SI if subir else CASILLA_NO
	_opcion_ascenso.color_texto = Color("7cf08a") if subir else COLOR_GRIS
	_opcion_ascenso.ayuda = ("Ascenso activado\nAl ganar subes de piso" if subir
		else "Ascenso apagado\nAl ganar repites el piso")
	_opcion_descenso.icono = CASILLA_SI if bajar else CASILLA_NO
	_opcion_descenso.color_texto = Color("7cf08a") if bajar else COLOR_GRIS
	_opcion_descenso.ayuda = ("Descenso activado\nAl perder bajas 1 piso" if bajar
		else "Descenso apagado\nAl perder reintentas el piso")


# --- Dibujo ------------------------------------------------------------------------------

func _draw() -> void:
	_dibujar_piso()
	_dibujar_jefe()
	_dibujar_paneles_abajo()
	_dibujar_anuncio()
	_dibujar_ayuda()


func _dibujar_piso() -> void:
	var mapa: DatosMapa = Progreso.mapa
	var texto := "%s  %d/%d" % [mapa.nombre, Progreso.piso, mapa.pisos]
	var total: int = director.total_hordas
	var ancho_puntos := total * 6 + 7
	var ancho := maxi(TextoPixel.ancho(texto), ancho_puntos) + 8
	BotonPixel.marco(self, Rect2(2, 2, ancho, 18), COLOR_PANEL, COLOR_BORDE_PANEL)
	TextoPixel.dibujar(self, Vector2(6, 5), mapa.nombre, Color.WHITE)
	TextoPixel.dibujar(self, Vector2(6 + TextoPixel.ancho(mapa.nombre + "  "), 5),
		"%d/%d" % [Progreso.piso, mapa.pisos], COLOR_ORO)
	# Puntos de hordas: hechas (doradas), actual (parpadea), pendientes (grises) y el jefe.
	var actual: int = director.horda
	var parpadeo := int(Time.get_ticks_msec() / 300) % 2 == 0
	for i in total + 1:
		var x := 6 + i * 6
		var es_jefe := i == total
		var hecho := i + 1 < actual
		var es_actual := i + 1 == actual
		var color := COLOR_GRIS.darkened(0.4)
		if hecho:
			color = COLOR_ORO
		elif es_actual:
			color = Color.WHITE if parpadeo else COLOR_GRIS
		if es_jefe:
			# Puntito rojo con corona.
			var c := Color("e05a5a") if not hecho else COLOR_ORO
			if es_actual:
				c = Color("ff6b6b") if parpadeo else Color("a03a4a")
			draw_rect(Rect2(x, 13, 5, 4), c)
			draw_rect(Rect2(x, 12, 1, 1), COLOR_ORO)
			draw_rect(Rect2(x + 2, 12, 1, 1), COLOR_ORO)
			draw_rect(Rect2(x + 4, 12, 1, 1), COLOR_ORO)
		else:
			draw_rect(Rect2(x, 13, 4, 4), color)


func _dibujar_jefe() -> void:
	if not is_instance_valid(director.jefe) or not director.jefe_anunciado:
		return
	var jefe: Enemigo = director.jefe
	var c: Combatiente = jefe.combatiente
	if not c.esta_vivo():
		return
	var ancho := 84
	var x := roundf(120 - ancho / 2.0)
	BotonPixel.marco(self, Rect2(x - 3, 2, ancho + 6, 16), COLOR_PANEL, COLOR_JEFE.darkened(0.3))
	TextoPixel.dibujar_centrado(self, 120, 5, jefe.datos.nombre, Color("e8c8ff"))
	var lleno := ceili(ancho * c.fraccion_vida())
	draw_rect(Rect2(x, 12, ancho, 3), Color(0.25, 0.2, 0.3))
	draw_rect(Rect2(x, 12, lleno, 3), COLOR_JEFE)
	draw_rect(Rect2(x, 12, lleno, 1), COLOR_JEFE.lightened(0.3))


func _dibujar_paneles_abajo() -> void:
	# Panel de habilidades (los botones van encima).
	var ancho_izq := _boton_auto.position.x + _boton_auto.size.x + 3
	BotonPixel.marco(self, Rect2(1, 114, ancho_izq, 22), COLOR_PANEL, COLOR_BORDE_PANEL)
	# Panel de oro, nivel y experiencia.
	var x0 := 186.0
	BotonPixel.marco(self, Rect2(x0, 114, 240 - x0 - 1, 22), COLOR_PANEL, COLOR_BORDE_PANEL)
	draw_texture(ICONO_MONEDA, Vector2(x0 + 4, 117))
	var oro := str(Progreso.oro)
	TextoPixel.dibujar(self, Vector2(236 - TextoPixel.ancho(oro), 117), oro, COLOR_ORO)
	TextoPixel.dibujar(self, Vector2(x0 + 4, 124), "Nv", COLOR_GRIS)
	var nivel := str(Progreso.nivel)
	TextoPixel.dibujar(self, Vector2(236 - TextoPixel.ancho(nivel), 124), nivel, Color.WHITE)
	var ancho_barra := 236 - (x0 + 4)
	var frac := float(Progreso.experiencia) / Progreso.experiencia_para_subir()
	draw_rect(Rect2(x0 + 4, 131, ancho_barra, 2), Color(0.25, 0.2, 0.3))
	draw_rect(Rect2(x0 + 4, 131, ceili(ancho_barra * frac), 2), COLOR_EXP)


func _dibujar_anuncio() -> void:
	if _anuncio_t > ANUNCIO_DURACION:
		return
	var t := _anuncio_t
	var entrada := clampf(t / 0.18, 0.0, 1.0)
	var salida := clampf((ANUNCIO_DURACION - t) / 0.35, 0.0, 1.0)
	var alfa := minf(entrada, salida)
	# Franja oscura que se abre desde el centro.
	var ancho_franja := 240.0 * ease(entrada, 0.4)
	var franja := Rect2(120 - ancho_franja / 2.0, 40, ancho_franja, 26 if _anuncio_sub != "" else 18)
	draw_rect(franja, Color(0.06, 0.06, 0.12, 0.6 * alfa))
	draw_rect(Rect2(franja.position.x, franja.position.y, franja.size.x, 1), Color(_anuncio_color, 0.5 * alfa))
	draw_rect(Rect2(franja.position.x, franja.end.y - 1, franja.size.x, 1), Color(_anuncio_color, 0.5 * alfa))
	# El título cae un poco al entrar.
	var y := 44.0 - 4.0 * (1.0 - ease(entrada, 0.3))
	TextoPixel.dibujar_centrado(self, 120, roundf(y), _anuncio_titulo, Color(_anuncio_color, alfa),
		Color(0.05, 0.05, 0.1, 0.9 * alfa), 2)
	if _anuncio_sub != "":
		TextoPixel.dibujar_centrado(self, 120, 57, _anuncio_sub, Color(1, 1, 1, alfa), Color(0.05, 0.05, 0.1, 0.9 * alfa))


func _dibujar_ayuda() -> void:
	var b: BotonPixel = null
	for boton in _botones_habilidad + [_boton_auto, _boton_pisos, _opcion_ascenso, _opcion_descenso]:
		if boton.encima and boton.is_visible_in_tree():
			b = boton
	if b == null or b.ayuda.is_empty():
		return
	var lineas := b.ayuda.split("\n")
	var ancho := 0
	for l in lineas:
		ancho = maxi(ancho, TextoPixel.ancho(l))
	var alto := lineas.size() * 7 + 4
	var x := clampf(b.global_position.x, 2, 238 - ancho - 6)
	var y := 114 - alto - 2  # encima del panel de abajo
	if _menu_pisos.visible:
		y = _menu_pisos.position.y - alto - 2
		if b == _opcion_ascenso or b == _opcion_descenso:
			x = clampf(_menu_pisos.position.x + _menu_pisos.size.x + 2, 2, 238 - ancho - 6)
			y = _menu_pisos.position.y
	BotonPixel.marco(self, Rect2(x, y, ancho + 6, alto), Color(0.06, 0.06, 0.12, 0.95), COLOR_BORDE_PANEL)
	for i in lineas.size():
		TextoPixel.dibujar(self, Vector2(x + 3, y + 3 + i * 7), lineas[i], Color.WHITE if i == 0 else COLOR_GRIS)
