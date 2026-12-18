class_name DatosMapa
extends Resource
## Ficha de un mapa: cuántos pisos tiene, qué enemigos salen y cómo crecen piso a piso.

@export var id := ""
@export var nombre := ""
@export var pisos := 10
@export var enemigos: Array[DatosEnemigo] = []
@export var jefe: DatosEnemigo
@export_group("Hordas")
## Hordas normales en el piso 1 (después viene el jefe).
@export var hordas_base := 3
## Cada cuántos pisos sale una horda más.
@export var pisos_por_horda_extra := 3
@export var hordas_max := 6
## Máximo de enemigos en una horda.
@export var enemigos_max := 3
@export_group("Dificultad por piso")
## Cuánto crece la vida de los enemigos en cada piso (0.3 = +30 % por piso).
@export var vida_por_piso := 0.3
@export var ataque_por_piso := 0.22
@export var recompensa_por_piso := 0.25


func hordas_en_piso(piso: int) -> int:
	return mini(hordas_base + (piso - 1) / pisos_por_horda_extra, hordas_max)


## Escala una estadística del piso 1 al piso dado.
func escalar(valor: float, por_piso: float, piso: int) -> float:
	return valor * (1.0 + por_piso * (piso - 1))
