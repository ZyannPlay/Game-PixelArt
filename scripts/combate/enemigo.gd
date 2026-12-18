class_name Enemigo
extends Node2D
## Un enemigo en el mundo, creado a partir de su ficha (DatosEnemigo) y escalado al piso.
## Su origen está en los pies, sobre el suelo.

var datos: DatosEnemigo
var es_jefe := false
var oro := 0
var experiencia := 0
var combatiente: CombatienteEnemigo
var sprite: AnimatedSprite2D

var _t := randf() * TAU


func preparar(ficha: DatosEnemigo, mapa: DatosMapa, piso: int, jefe: bool, capa_efectos: Node2D) -> void:
	datos = ficha
	es_jefe = jefe
	name = ficha.id
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = _crear_animaciones(ficha)
	sprite.centered = false
	sprite.offset = Vector2(-ficha.tam_cuadro / 2, -ficha.tam_cuadro)
	sprite.play("quieto")
	sprite.frame = randi() % sprite.sprite_frames.get_frame_count("quieto")
	add_child(sprite)

	combatiente = CombatienteEnemigo.new()
	combatiente.name = "Combatiente"
	add_child(combatiente)
	combatiente.datos = ficha
	combatiente.nombre = ficha.nombre
	combatiente.dir = -1
	combatiente.alto = ficha.tam_cuadro
	combatiente.vida_max = roundi(mapa.escalar(ficha.vida, mapa.vida_por_piso, piso))
	combatiente.vida = combatiente.vida_max
	combatiente.ataque = roundi(mapa.escalar(ficha.ataque, mapa.ataque_por_piso, piso))
	combatiente.defensa = ficha.defensa + (piso - 1) / 3
	combatiente.cadencia = ficha.cadencia
	combatiente.color_chispas = _color_principal(ficha)
	combatiente.distancia_suelo = ficha.altura
	combatiente.configurar(self, sprite, capa_efectos)
	if jefe:
		combatiente.barra.mostrar = false  # el jefe usa la barra grande de la interfaz
	oro = roundi(mapa.escalar(ficha.oro, mapa.recompensa_por_piso, piso))
	experiencia = roundi(mapa.escalar(ficha.experiencia, mapa.recompensa_por_piso, piso))


func _process(delta: float) -> void:
	# Los que vuelan flotan arriba y abajo.
	if datos.movimiento == DatosEnemigo.Movimiento.VUELO and not combatiente.ocupado and combatiente.esta_vivo():
		_t += delta * 4.0
		sprite.position.y = roundf(sin(_t) * 2.0)


func ancho() -> int:
	return datos.tam_cuadro


func _crear_animaciones(ficha: DatosEnemigo) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.rename_animation("default", "quieto")
	frames.set_animation_speed("quieto", ficha.fps)
	for i in ficha.hoja.get_width() / ficha.tam_cuadro:
		var cuadro := AtlasTexture.new()
		cuadro.atlas = ficha.hoja
		cuadro.region = Rect2(i * ficha.tam_cuadro, 0, ficha.tam_cuadro, ficha.tam_cuadro)
		frames.add_frame("quieto", cuadro)
	return frames


## El color más común del primer cuadro (sin contar el contorno), para las chispas.
static func _color_principal(ficha: DatosEnemigo) -> Color:
	var img := ficha.hoja.get_image()
	if img == null:
		return Color.WHITE
	var cuenta := {}
	for y in ficha.tam_cuadro:
		for x in ficha.tam_cuadro:
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c.get_luminance() > 0.2:
				cuenta[c] = cuenta.get(c, 0) + 1
	var mejor := Color.WHITE
	var max_cuenta := 0
	for c in cuenta:
		if cuenta[c] > max_cuenta:
			max_cuenta = cuenta[c]
			mejor = c
	return mejor
