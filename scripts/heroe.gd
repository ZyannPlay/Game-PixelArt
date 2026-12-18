extends Node2D
## El héroe camina solo hacia la derecha, sin parar.
## Para detenerlo (por ejemplo, al empezar un combate) pon `caminando = false`.

signal se_detuvo
signal reanudo

## Velocidad en píxeles por segundo (resolución interna 240x135).
@export var velocidad := 28.0
@export var caminando := true:
	set(valor):
		if caminando == valor:
			return
		caminando = valor
		if is_node_ready():
			_actualizar_animacion()
		if caminando:
			reanudo.emit()
		else:
			se_detuvo.emit()

const HOJA := preload("res://assets/heroe.png")
const TAM_CUADRO := 16

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	sprite.sprite_frames = _crear_animaciones()
	_actualizar_animacion()


func _process(delta: float) -> void:
	if caminando:
		position.x += velocidad * delta


func _actualizar_animacion() -> void:
	sprite.play("caminar" if caminando else "quieto")


func _crear_animaciones() -> SpriteFrames:
	# La hoja heroe.png tiene 4 cuadros de 16x16 en fila.
	var frames := SpriteFrames.new()
	frames.rename_animation("default", "caminar")
	frames.set_animation_speed("caminar", 8.0)
	for i in HOJA.get_width() / TAM_CUADRO:
		var cuadro := AtlasTexture.new()
		cuadro.atlas = HOJA
		cuadro.region = Rect2(i * TAM_CUADRO, 0, TAM_CUADRO, TAM_CUADRO)
		frames.add_frame("caminar", cuadro)
	frames.add_animation("quieto")
	frames.add_frame("quieto", frames.get_frame_texture("caminar", 1))
	return frames
