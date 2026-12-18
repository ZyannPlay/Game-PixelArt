class_name BarraVida
extends Node2D
## Barrita de vida pixelada encima de un combatiente. Muestra en blanco la vida que se
## acaba de perder y la va vaciando poco a poco.

var combatiente: Combatiente
var ancho := 14
var color_lleno := Color("e05a5a")
var mostrar := true

var _mostrada := 1.0  # fracción de la parte blanca (vida perdida reciente)


func _ready() -> void:
	z_index = 30


func _process(delta: float) -> void:
	var real := combatiente.fraccion_vida()
	if _mostrada > real:
		_mostrada = maxf(real, _mostrada - delta * 0.8)
	else:
		_mostrada = real
	visible = mostrar and combatiente.esta_vivo()
	queue_redraw()


func _draw() -> void:
	var real := combatiente.fraccion_vida()
	draw_rect(Rect2(-1, -1, ancho + 2, 4), Color(0.1, 0.1, 0.18, 0.85))
	draw_rect(Rect2(0, 0, ancho, 2), Color(0.25, 0.2, 0.3))
	var px_blanco := ceili(ancho * _mostrada)
	var px_real := ceili(ancho * real)
	if px_blanco > px_real:
		draw_rect(Rect2(px_real, 0, px_blanco - px_real, 2), Color(1, 1, 1, 0.9))
	var color := color_lleno
	if real < 0.3 and int(Time.get_ticks_msec() / 200) % 2 == 0:
		color = color.lightened(0.4)
	draw_rect(Rect2(0, 0, px_real, 2), color)
	draw_rect(Rect2(0, 0, px_real, 1), color.lightened(0.25))
