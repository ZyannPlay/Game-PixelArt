class_name TextoPixel
extends RefCounted
## Dibuja texto con la fuente pixel 3x5 de assets/fuente.png (generada por herramientas/generar_sprites.py).
## Solo tiene mayúsculas, números y algunos signos: las minúsculas se pasan a mayúsculas y
## se quitan las tildes. La "x" minúscula se dibuja como signo de multiplicar.

const FUENTE := preload("res://assets/fuente.png")
const CARACTERES := " 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ/:+-!.%?x(),"
const ANCHO_CELDA := 4
const ALTO := 5
const SIN_TILDE := {"Á": "A", "É": "E", "Í": "I", "Ó": "O", "Ú": "U", "Ü": "U", "Ñ": "N", "¡": "!", "¿": "?"}


static func normalizar(texto: String) -> String:
	var salida := ""
	for c in texto:
		if c != "x":
			c = c.to_upper()
			c = SIN_TILDE.get(c, c)
		salida += c
	return salida


static func ancho(texto: String, escala := 1) -> int:
	if texto.is_empty():
		return 0
	return (normalizar(texto).length() * ANCHO_CELDA - 1) * escala


## Dibuja `texto` en `lienzo` con la esquina superior izquierda en `pos`.
## `sombra` con alfa 0 la desactiva.
static func dibujar(lienzo: CanvasItem, pos: Vector2, texto: String, color := Color.WHITE,
		sombra := Color(0.1, 0.1, 0.18, 0.9), escala := 1) -> void:
	texto = normalizar(texto)
	pos = pos.round()
	if sombra.a > 0.0:
		_dibujar_linea(lienzo, pos + Vector2(escala, escala), texto, sombra, escala)
	_dibujar_linea(lienzo, pos, texto, color, escala)


static func dibujar_centrado(lienzo: CanvasItem, centro_x: float, y: float, texto: String,
		color := Color.WHITE, sombra := Color(0.1, 0.1, 0.18, 0.9), escala := 1) -> void:
	dibujar(lienzo, Vector2(roundf(centro_x - ancho(texto, escala) / 2.0), y), texto, color, sombra, escala)


static func _dibujar_linea(lienzo: CanvasItem, pos: Vector2, texto: String, color: Color, escala: int) -> void:
	for i in texto.length():
		var indice := CARACTERES.find(texto[i])
		if indice <= 0:  # espacio o carácter desconocido
			continue
		var origen := Rect2(indice * ANCHO_CELDA, 0, 3, ALTO)
		var destino := Rect2(pos + Vector2(i * ANCHO_CELDA * escala, 0), Vector2(3, ALTO) * escala)
		lienzo.draw_texture_rect_region(FUENTE, destino, origen, color)
