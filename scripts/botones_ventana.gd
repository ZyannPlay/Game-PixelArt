extends Control
## Botones de la esquina: alternar mini/pantalla completa y cerrar.
## En modo mini solo aparecen al pasar el ratón por encima de la ventana.

const ICONO_EXPANDIR := preload("res://assets/icono_expandir.png")
const ICONO_REDUCIR := preload("res://assets/icono_reducir.png")

@onready var boton_modo: TextureButton = $Botones/Modo
@onready var boton_cerrar: TextureButton = $Botones/Cerrar

var _raton_dentro := false
var _tween: Tween


func _ready() -> void:
	boton_modo.pressed.connect(Ventana.alternar)
	boton_cerrar.pressed.connect(get_tree().quit)
	Ventana.modo_cambiado.connect(_al_cambiar_modo)
	get_window().mouse_entered.connect(_al_cambiar_raton.bind(true))
	get_window().mouse_exited.connect(_al_cambiar_raton.bind(false))
	_al_cambiar_modo(Ventana.es_mini)


func _al_cambiar_modo(es_mini: bool) -> void:
	boton_modo.texture_normal = ICONO_EXPANDIR if es_mini else ICONO_REDUCIR
	boton_modo.tooltip_text = "Pantalla completa (F11)" if es_mini else "Volver a mini (Esc)"
	_actualizar_visibilidad()


func _al_cambiar_raton(dentro: bool) -> void:
	_raton_dentro = dentro
	_actualizar_visibilidad()


func _actualizar_visibilidad() -> void:
	var visible_ahora := _raton_dentro or not Ventana.es_mini
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0 if visible_ahora else 0.0, 0.15)
