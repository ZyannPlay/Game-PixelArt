class_name Efectos
extends RefCounted
## Efectos visuales pequeños y pixelados: números de daño, chispas y cortes.
## Todos se colocan en coordenadas del mundo dentro de `capa` y se borran solos.

const COLOR_DANO := Color("ffffff")
const COLOR_CRITICO := Color("ffd84a")
const COLOR_CURA := Color("7cf08a")
const COLOR_ORO := Color("f2c14e")
const COLOR_HABILIDAD := Color("ff9f43")


static func numero(capa: Node, pos: Vector2, texto: String, color := COLOR_DANO, grande := false) -> void:
	var n := NumeroFlotante.new()
	n.texto = texto
	n.color = color
	n.escala = 2 if grande else 1
	n.position = pos.round()
	capa.add_child(n)


static func chispas(capa: Node, pos: Vector2, color: Color, cantidad := 6, fuerza := 40.0, hacia_arriba := false) -> void:
	var c := Chispas.new()
	c.position = pos.round()
	c.color = color
	c.cantidad = cantidad
	c.fuerza = fuerza
	c.hacia_arriba = hacia_arriba
	capa.add_child(c)


static func corte(capa: Node, pos: Vector2, variante := 0) -> void:
	var c := Corte.new()
	c.position = pos.round()
	c.variante = variante
	capa.add_child(c)


## Texto que sube y se desvanece.
class NumeroFlotante extends Node2D:
	var texto := ""
	var color := Color.WHITE
	var escala := 1
	var _t := 0.0
	const DURACION := 0.9

	func _ready() -> void:
		z_index = 50
		position.x += randi_range(-3, 3)

	func _process(delta: float) -> void:
		_t += delta
		# Salta un poco al principio y luego flota hacia arriba.
		position.y -= (34.0 if _t < 0.15 else 10.0) * delta
		modulate.a = clampf(1.0 - (_t - 0.55) / (DURACION - 0.55), 0.0, 1.0)
		if _t >= DURACION:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var x := -TextoPixel.ancho(texto, escala) / 2.0
		TextoPixel.dibujar(self, Vector2(x, 0).round() - position.posmod(1.0), texto, color, Color(0.1, 0.1, 0.18, 0.95), escala)


## Partículas de 1 px con gravedad.
class Chispas extends Node2D:
	var color := Color.WHITE
	var cantidad := 6
	var fuerza := 40.0
	var hacia_arriba := false
	var _p: Array[Vector2] = []
	var _v: Array[Vector2] = []
	var _t := 0.0
	const DURACION := 0.6

	func _ready() -> void:
		z_index = 40
		for i in cantidad:
			_p.append(Vector2.ZERO)
			var ang := randf_range(-PI, 0.0) if not hacia_arriba else randf_range(-PI * 0.75, -PI * 0.25)
			_v.append(Vector2.from_angle(ang) * randf_range(0.4, 1.0) * fuerza)

	func _process(delta: float) -> void:
		_t += delta
		for i in _p.size():
			_v[i].y += (20.0 if hacia_arriba else 160.0) * delta
			_p[i] += _v[i] * delta
		if _t >= DURACION:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var c := color
		c.a = clampf(1.0 - _t / DURACION, 0.0, 1.0) * 1.4
		for p in _p:
			draw_rect(Rect2(p.round(), Vector2.ONE), c)


## Destello de corte en diagonal.
class Corte extends Node2D:
	var variante := 0
	var _t := 0.0
	const DURACION := 0.18

	func _ready() -> void:
		z_index = 45

	func _process(delta: float) -> void:
		_t += delta
		if _t >= DURACION:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var avance := _t / DURACION
		var largo := 10
		var sentido := 1 if variante % 2 == 0 else -1
		for i in largo:
			var k := float(i) / largo
			if k > avance * 1.6 or k < avance - 0.4:
				continue
			var p := Vector2(i - largo / 2, (largo / 2 - i) * sentido)
			draw_rect(Rect2(p, Vector2.ONE), Color(1, 1, 1, 1.0 - avance * 0.6))
			draw_rect(Rect2(p + Vector2(1, 0), Vector2.ONE), Color(0.8, 0.85, 1.0, 0.7 - avance * 0.5))
