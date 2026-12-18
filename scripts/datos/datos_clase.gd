class_name DatosClase
extends Resource
## Ficha de una clase jugable (Luchador, Mago, Sacerdote, Asesino...).
## Se edita en el inspector de Godot (archivos .tres en datos/clases/).

@export var id := ""
@export var nombre := ""
@export_group("Estadísticas en nivel 1")
@export var vida := 60
@export var ataque := 8
@export var defensa := 1
## Segundos entre ataques normales.
@export var cadencia := 1.1
@export_range(0.0, 1.0) var critico := 0.1
@export_group("Crecimiento por nivel")
@export var vida_por_nivel := 12
@export var ataque_por_nivel := 2.0
@export var defensa_por_nivel := 0.5
@export_group("")
@export var habilidades: Array[DatosHabilidad] = []


func vida_en_nivel(nivel: int) -> int:
	return vida + vida_por_nivel * (nivel - 1)


func ataque_en_nivel(nivel: int) -> int:
	return roundi(ataque + ataque_por_nivel * (nivel - 1))


func defensa_en_nivel(nivel: int) -> int:
	return floori(defensa + defensa_por_nivel * (nivel - 1))
