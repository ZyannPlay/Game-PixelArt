class_name Heroe
extends Node2D
## El héroe camina solo hacia la derecha, sin parar.
## Para detenerlo (por ejemplo, al empezar un combate) pon `caminando = false`.
## Animaciones: "caminar", "quieto", y para el combate "preparar" y "golpe".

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
const HOJA_ATAQUE := preload("res://assets/heroe_ataque.png")
const TAM_CUADRO := 16
const ANCHO_CUADRO_ATAQUE := 24
const ANIMACIONES_ATAQUE := ["preparar", "golpe"]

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
	# Ataque (heroe_ataque.png): 2 cuadros de 24x16, el cuerpo en el mismo sitio que al caminar.
	for i in ANIMACIONES_ATAQUE.size():
		var nombre: String = ANIMACIONES_ATAQUE[i]
		var cuadro := AtlasTexture.new()
		cuadro.atlas = HOJA_ATAQUE
		cuadro.region = Rect2(i * ANCHO_CUADRO_ATAQUE, 0, ANCHO_CUADRO_ATAQUE, TAM_CUADRO)
		frames.add_animation(nombre)
		frames.set_animation_loop(nombre, false)
		frames.add_frame(nombre, cuadro)
	return frames
