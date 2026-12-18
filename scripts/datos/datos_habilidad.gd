class_name DatosHabilidad
extends Resource
## Ficha de una habilidad. Se edita en el inspector de Godot (archivos .tres en datos/habilidades/).

enum Tipo { GOLPES, CURACION }
## Cuándo la lanza el modo Auto.
enum UsoAuto { SIEMPRE_EN_COMBATE, VIDA_BAJA }

@export var id := ""
@export var nombre := ""
@export_multiline var descripcion := ""
@export var icono: Texture2D
@export var tipo := Tipo.GOLPES
## Segundos hasta poder volver a usarla.
@export var recarga := 8.0
@export_group("Golpes")
## Número de golpes seguidos.
@export var golpes := 3
## Daño de cada golpe, como múltiplo del ataque.
@export var multiplicador := 0.8
@export_group("Curación")
## Vida que recupera, como fracción de la vida máxima.
@export_range(0.0, 1.0) var curacion := 0.35
@export_group("Modo Auto")
@export var uso_auto := UsoAuto.SIEMPRE_EN_COMBATE
## Con VIDA_BAJA: la usa cuando la vida baja de esta fracción.
@export_range(0.0, 1.0) var umbral_vida := 0.45
