class_name Combatiente
extends Node
## Lo que comparte cualquiera que pelea (héroe o enemigo): vida, ataque, ritmo de golpes,
## y las animaciones de recibir daño, curarse y morir.
## Se añade como hijo del nodo visible (`cuerpo`) y anima su `sprite`.
## Las subclases cambian cómo se ve el ataque (_anim_preparar, _anim_impacto, _anim_volver).

signal vida_cambio
signal golpeado(dano: int, critico: bool)
signal murio

const SHADER_DESTELLO := preload("res://scripts/combate/destello.gdshader")
const DEFENSA_MIN_DANO := 1

var nombre := ""
var vida_max := 1
var vida := 1
var ataque := 1
var defensa := 0
## Segundos entre ataques normales.
var cadencia := 1.0
var critico := 0.05
## Hacia dónde mira: 1 derecha, -1 izquierda.
var dir := 1
## Alto del sprite en píxeles (para colocar la barra y los números).
var alto := 16
var color_chispas := Color.WHITE

var cuerpo: Node2D
var sprite: AnimatedSprite2D
var efectos: Node2D  ## Capa del mundo donde van números y chispas.
var barra: BarraVida
var sombra: Sombra
## Píxeles entre los pies y el suelo (para que la sombra de los que vuelan quede abajo).
var distancia_suelo := 0
## true mientras hace una animación de ataque o habilidad.
var ocupado := false

var _espera := 0.0
var _material: ShaderMaterial
var _tween_destello: Tween
var _tween_retroceso: Tween


func configurar(nuevo_cuerpo: Node2D, nuevo_sprite: AnimatedSprite2D, capa_efectos: Node2D) -> void:
	cuerpo = nuevo_cuerpo
	sprite = nuevo_sprite
	efectos = capa_efectos
	_material = ShaderMaterial.new()
	_material.shader = SHADER_DESTELLO
	sprite.material = _material
	barra = BarraVida.new()
	barra.combatiente = self
	cuerpo.add_child(barra)
	colocar_barra()
	sombra = Sombra.new()
	sombra.ancho = clampi(alto - 4, 8, 26)
	sombra.position.y = distancia_suelo
	cuerpo.add_child(sombra)
	cuerpo.move_child(sombra, 0)


func colocar_barra() -> void:
	barra.position = Vector2(-barra.ancho / 2.0, -alto - 4).round()


func esta_vivo() -> bool:
	return vida > 0


func fraccion_vida() -> float:
	return float(vida) / maxf(vida_max, 1)


## Cuenta el tiempo para el siguiente golpe. Devuelve true cuando toca atacar.
func toca_atacar(delta: float) -> bool:
	if ocupado or not esta_vivo():
		return false
	_espera += delta
	if _espera >= cadencia:
		_espera = 0.0
		return true
	return false


## Empieza la cuenta con algo de azar, para que no golpeen todos a la vez.
func reiniciar_ritmo(adelanto := 0.0) -> void:
	_espera = clampf(adelanto, 0.0, cadencia * 0.9)


func punto_impacto() -> Vector2:
	return cuerpo.global_position + Vector2(0, -alto / 2.0)


# --- Atacar ------------------------------------------------------------------------

func atacar(objetivo: Combatiente, multiplicador := 1.0) -> void:
	ocupado = true
	await _anim_preparar()
	if esta_vivo():
		await _anim_impacto()
		if esta_vivo() and objetivo.esta_vivo():
			_golpear(objetivo, multiplicador)
		await _anim_volver()
	ocupado = false


func _golpear(objetivo: Combatiente, multiplicador: float, variante_corte := -1) -> void:
	var bruto := ataque * multiplicador * randf_range(0.85, 1.15)
	var es_critico := randf() < critico
	if es_critico:
		bruto *= 1.6
	var dano := maxi(DEFENSA_MIN_DANO, roundi(bruto - objetivo.defensa))
	if variante_corte >= 0:
		Efectos.corte(efectos, objetivo.punto_impacto(), variante_corte)
	objetivo.recibir(dano, es_critico)


func _anim_preparar() -> void:
	await _esperar(0.12)


func _anim_impacto() -> void:
	var t := _nuevo_tween()
	t.tween_property(sprite, "position:x", 5.0 * dir, 0.05)
	await t.finished


func _anim_volver() -> void:
	var t := _nuevo_tween()
	t.tween_property(sprite, "position", Vector2.ZERO, 0.14)
	await t.finished


# --- Recibir -----------------------------------------------------------------------

func recibir(dano: int, es_critico := false) -> void:
	if not esta_vivo():
		return
	vida = maxi(0, vida - dano)
	vida_cambio.emit()
	golpeado.emit(dano, es_critico)
	destello(Color.WHITE, 0.14 if not es_critico else 0.2)
	_retroceso(3.0 if not es_critico else 5.0)
	var pos_numero := cuerpo.global_position + Vector2(0, -alto - 8)
	if es_critico:
		Efectos.numero(efectos, pos_numero, "%d!" % dano, Efectos.COLOR_CRITICO, true)
	else:
		Efectos.numero(efectos, pos_numero, str(dano), Efectos.COLOR_DANO)
	Efectos.chispas(efectos, punto_impacto(), Color.WHITE, 4 if not es_critico else 8)
	if vida == 0:
		morir()


func curar(cantidad: int) -> void:
	if not esta_vivo():
		return
	var antes := vida
	vida = mini(vida_max, vida + cantidad)
	vida_cambio.emit()
	destello(Efectos.COLOR_CURA, 0.35)
	Efectos.numero(efectos, cuerpo.global_position + Vector2(0, -alto - 8), "+%d" % (vida - antes), Efectos.COLOR_CURA)
	Efectos.chispas(efectos, punto_impacto(), Efectos.COLOR_CURA, 10, 26.0, true)


func morir() -> void:
	murio.emit()


func destello(color: Color, duracion: float) -> void:
	if _tween_destello:
		_tween_destello.kill()
	_material.set_shader_parameter("color_destello", color)
	_material.set_shader_parameter("destello", 1.0)
	_tween_destello = create_tween()
	_tween_destello.tween_interval(duracion * 0.4)
	_tween_destello.tween_method(func(v: float): _material.set_shader_parameter("destello", v), 1.0, 0.0, duracion * 0.6)


func _retroceso(px: float) -> void:
	if ocupado:
		return  # no interrumpir su propio ataque
	if _tween_retroceso:
		_tween_retroceso.kill()
	_tween_retroceso = create_tween()
	_tween_retroceso.tween_property(sprite, "position:x", -px * dir, 0.04)
	_tween_retroceso.tween_property(sprite, "position:x", 0.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# --- Utilidades --------------------------------------------------------------------

func _nuevo_tween() -> Tween:
	if _tween_retroceso:
		_tween_retroceso.kill()
	return create_tween()


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, false).timeout


## Sombra ovalada en el suelo, debajo del sprite.
class Sombra extends Node2D:
	var ancho := 10

	func _draw() -> void:
		var c := Color(0.08, 0.12, 0.1, 0.28)
		var mitad := ancho / 2
		draw_rect(Rect2(-mitad + 1, -1, ancho - 2, 1), c)
		draw_rect(Rect2(-mitad, 0, ancho, 1), c)
