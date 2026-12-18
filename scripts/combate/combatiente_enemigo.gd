class_name CombatienteEnemigo
extends Combatiente
## Un enemigo en combate. Su forma de atacar depende de su ficha:
## SALTO (se aplasta y salta encima), EMBESTIDA (se echa atrás y carga) o VUELO (se lanza en picado).

var datos: DatosEnemigo


func _anim_preparar() -> void:
	var t := _nuevo_tween()
	match datos.movimiento:
		DatosEnemigo.Movimiento.SALTO:
			t.tween_property(sprite, "scale", Vector2(1.25, 0.7), 0.18).set_ease(Tween.EASE_OUT)
		DatosEnemigo.Movimiento.EMBESTIDA:
			t.tween_property(sprite, "position:x", 4.0, 0.2).set_ease(Tween.EASE_OUT)
		DatosEnemigo.Movimiento.VUELO:
			t.tween_property(sprite, "position:y", -6.0, 0.18).set_ease(Tween.EASE_OUT)
	await t.finished


func _anim_impacto() -> void:
	var alcance := -8.0 if datos.tam_cuadro <= 16 else -10.0
	var t := _nuevo_tween()
	match datos.movimiento:
		DatosEnemigo.Movimiento.SALTO:
			t.set_parallel()
			t.tween_property(sprite, "scale", Vector2(0.85, 1.2), 0.08)
			t.tween_property(sprite, "position:x", alcance, 0.16)
			t.tween_property(sprite, "position:y", -7.0, 0.08).set_ease(Tween.EASE_OUT)
			t.chain().tween_property(sprite, "position:y", 0.0, 0.08).set_ease(Tween.EASE_IN)
			t.tween_property(sprite, "scale", Vector2(1.15, 0.85), 0.08)
		DatosEnemigo.Movimiento.EMBESTIDA:
			t.tween_property(sprite, "position:x", alcance, 0.07).set_ease(Tween.EASE_IN)
		DatosEnemigo.Movimiento.VUELO:
			t.set_parallel()
			t.tween_property(sprite, "position:x", alcance - 2.0, 0.1).set_ease(Tween.EASE_IN)
			t.tween_property(sprite, "position:y", 4.0, 0.1).set_ease(Tween.EASE_IN)
	await t.finished


func _anim_volver() -> void:
	var t := _nuevo_tween()
	t.set_parallel()
	t.tween_property(sprite, "position", Vector2.ZERO, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "scale", Vector2.ONE, 0.2)
	await t.finished


func morir() -> void:
	ocupado = true
	destello(Color.WHITE, 0.25)
	var t := create_tween()
	t.tween_interval(0.1)
	t.tween_property(sprite, "scale", Vector2(1.4, 0.4), 0.12).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(sprite, "modulate:a", 0.0, 0.25)
	Efectos.chispas(efectos, punto_impacto(), color_chispas, 10 if alto <= 16 else 24, 55.0)
	super()
	await t.finished
	cuerpo.queue_free()
