class_name CombatienteHeroe
extends Combatiente
## El héroe en combate: ataque con espada, golpe múltiple, caída al perder y vuelta a la vida.

const COLOR_BARRA := Color("6fd36f")


func configurar(nuevo_cuerpo: Node2D, nuevo_sprite: AnimatedSprite2D, capa_efectos: Node2D) -> void:
	super(nuevo_cuerpo, nuevo_sprite, capa_efectos)
	dir = 1
	barra.color_lleno = COLOR_BARRA
	color_chispas = Color("3a5fcd")


## Copia las estadísticas de la clase y el nivel actuales. Con `llenar` recupera toda la vida.
func actualizar_estadisticas(llenar := false) -> void:
	var clase := Progreso.clase
	nombre = clase.nombre
	var vida_max_antes := vida_max
	vida_max = Progreso.vida_max()
	ataque = Progreso.ataque()
	defensa = Progreso.defensa()
	cadencia = clase.cadencia
	critico = clase.critico
	if llenar:
		vida = vida_max
	elif vida_max > vida_max_antes:
		vida += vida_max - vida_max_antes
	vida_cambio.emit()


func _anim_preparar() -> void:
	sprite.play("preparar")
	await _esperar(0.13)


func _anim_impacto() -> void:
	sprite.play("golpe")
	await super()


func _anim_volver() -> void:
	await _esperar(0.06)
	sprite.play("quieto")
	await super()


## Varios cortes seguidos (Golpe triple). Si el objetivo cae antes, para.
func golpe_multiple(objetivo: Combatiente, golpes: int, multiplicador: float) -> void:
	ocupado = true
	for i in golpes:
		if not esta_vivo() or not objetivo.esta_vivo():
			break
		sprite.play("preparar")
		await _esperar(0.07)
		sprite.play("golpe")
		var t := _nuevo_tween()
		t.tween_property(sprite, "position:x", 7.0, 0.04)
		await t.finished
		if objetivo.esta_vivo():
			_golpear(objetivo, multiplicador, i)
		var v := _nuevo_tween()
		v.tween_property(sprite, "position:x", 2.0, 0.06)
		await v.finished
	sprite.play("quieto")
	var fin := _nuevo_tween()
	fin.tween_property(sprite, "position", Vector2.ZERO, 0.12)
	await fin.finished
	ocupado = false


## Pose rápida al lanzar una habilidad que no es de golpes (por ejemplo, curarse).
func pose_habilidad() -> void:
	ocupado = true
	sprite.play("preparar")
	var t := _nuevo_tween()
	t.tween_property(sprite, "position:y", -3.0, 0.1).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "position:y", 0.0, 0.12).set_ease(Tween.EASE_IN)
	await t.finished
	sprite.play("quieto")
	ocupado = false


func morir() -> void:
	ocupado = true
	destello(Color("ff5a5a"), 0.4)
	sprite.play("quieto")
	var t := create_tween()
	t.tween_property(sprite, "position:y", -4.0, 0.12).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "position:y", 0.0, 0.12).set_ease(Tween.EASE_IN)
	t.tween_property(sprite, "scale", Vector2(1.3, 0.3), 0.1)
	t.tween_property(sprite, "modulate:a", 0.35, 0.3)
	Efectos.chispas(efectos, punto_impacto(), Color("ff8a8a"), 10, 50.0)
	super()


## Vuelve con toda la vida, parpadeando.
func revivir() -> void:
	actualizar_estadisticas(true)
	sprite.scale = Vector2.ONE
	sprite.position = Vector2.ZERO
	sprite.modulate.a = 1.0
	sprite.play("quieto")
	var t := create_tween()
	for i in 4:
		t.tween_property(sprite, "visible", false, 0.0).set_delay(0.08)
		t.tween_property(sprite, "visible", true, 0.0).set_delay(0.08)
	destello(Efectos.COLOR_CURA, 0.5)
	Efectos.chispas(efectos, punto_impacto(), Efectos.COLOR_CURA, 12, 30.0, true)
	await t.finished
	ocupado = false


## Celebración al subir de nivel.
func celebrar_nivel() -> void:
	destello(Efectos.COLOR_CRITICO, 0.5)
	Efectos.chispas(efectos, punto_impacto(), Efectos.COLOR_CRITICO, 16, 45.0, true)
