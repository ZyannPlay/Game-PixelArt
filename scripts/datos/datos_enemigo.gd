class_name DatosEnemigo
extends Resource
## Ficha de un enemigo. Sus valores son los del piso 1: el mapa los escala en pisos más altos.

enum Movimiento { SALTO, EMBESTIDA, VUELO }

@export var id := ""
@export var nombre := ""
## Hoja de animación en fila, mirando a la izquierda. Con los pies abajo del cuadro.
@export var hoja: Texture2D
@export var tam_cuadro := 16
@export var fps := 4.0
@export var movimiento := Movimiento.SALTO
## Píxeles por encima del suelo (para los que vuelan).
@export var altura := 0
@export_group("Estadísticas en piso 1")
@export var vida := 20
@export var ataque := 4
@export var defensa := 0
@export var cadencia := 1.4
@export var oro := 3
@export var experiencia := 4
