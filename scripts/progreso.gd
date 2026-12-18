extends Node
## Autoload "Progreso": el avance de la partida y las reglas de pisos.
##
## Reglas de pisos (pedidas por Zyann):
##  - Ascenso (`subir_al_ganar`, activado por defecto): al completar un piso se pasa al
##    siguiente. Desactivado, se repite el mismo piso.
##  - Descenso (`bajar_al_perder`, activado por defecto): al perder se baja 1 piso, y otro
##    más con cada derrota, hasta llegar a uno que el personaje pueda completar solo.
##    Desactivado, se reintenta el mismo piso.
##  - SUPOSICIÓN: tras perder en el piso N, el auto-subir se detiene en N-1 hasta que el
##    personaje suba de nivel. Así no entra en un bucle de subir y caer.
## Todo se guarda solo en user://progreso.cfg.

signal cambio  ## Cualquier dato cambió (para refrescar la interfaz).
signal subio_nivel(nivel: int)

const RUTA_GUARDADO := "user://progreso.cfg"
const MAPA_INICIAL := preload("res://datos/mapas/bosque.tres")
const CLASE_INICIAL := preload("res://datos/clases/luchador.tres")

var mapa: DatosMapa = MAPA_INICIAL
var clase: DatosClase = CLASE_INICIAL
var piso := 1
## Piso más alto al que el auto-subir puede llegar ahora mismo (baja al perder).
var tope_subida := 1
var piso_record := 1
var subir_al_ganar := true:
	set(v):
		subir_al_ganar = v
		_cambiado()
var bajar_al_perder := true:
	set(v):
		bajar_al_perder = v
		_cambiado()
var habilidades_auto := true:
	set(v):
		habilidades_auto = v
		_cambiado()
var nivel := 1
var experiencia := 0
var oro := 0

## Para pruebas: si está en true no lee ni escribe el archivo de guardado.
var sin_guardado := false


func _ready() -> void:
	tope_subida = mapa.pisos
	if "--sin-guardado" in OS.get_cmdline_user_args():
		sin_guardado = true
	cargar()


# --- Reglas de pisos ------------------------------------------------------------

func al_completar_piso() -> void:
	if subir_al_ganar and piso < mapa.pisos and piso < tope_subida:
		piso += 1
		piso_record = maxi(piso_record, piso)
	_cambiado()


## Piso al que irá el personaje si pierde ahora.
func piso_tras_perder() -> int:
	return maxi(1, piso - 1) if bajar_al_perder else piso


func al_perder() -> void:
	if bajar_al_perder:
		tope_subida = maxi(1, piso - 1)
		piso = maxi(1, piso - 1)
	_cambiado()


# --- Experiencia y oro ----------------------------------------------------------

func experiencia_para_subir() -> int:
	return roundi(18.0 * pow(nivel, 1.5))


func ganar(oro_ganado: int, exp_ganada: int) -> void:
	oro += oro_ganado
	experiencia += exp_ganada
	while experiencia >= experiencia_para_subir():
		experiencia -= experiencia_para_subir()
		nivel += 1
		tope_subida = mapa.pisos  # más fuerte: puede volver a intentarlo
		subio_nivel.emit(nivel)
	_cambiado()


# --- Estadísticas del personaje -------------------------------------------------

func vida_max() -> int:
	return clase.vida_en_nivel(nivel)


func ataque() -> int:
	return clase.ataque_en_nivel(nivel)


func defensa() -> int:
	return clase.defensa_en_nivel(nivel)


# --- Guardado ---------------------------------------------------------------------

func _cambiado() -> void:
	cambio.emit()
	guardar()


func guardar() -> void:
	if sin_guardado or not is_inside_tree():
		return
	var cfg := ConfigFile.new()
	cfg.set_value("partida", "mapa", mapa.id)
	cfg.set_value("partida", "piso", piso)
	cfg.set_value("partida", "tope_subida", tope_subida)
	cfg.set_value("partida", "piso_record", piso_record)
	cfg.set_value("partida", "nivel", nivel)
	cfg.set_value("partida", "experiencia", experiencia)
	cfg.set_value("partida", "oro", oro)
	cfg.set_value("opciones", "subir_al_ganar", subir_al_ganar)
	cfg.set_value("opciones", "bajar_al_perder", bajar_al_perder)
	cfg.set_value("opciones", "habilidades_auto", habilidades_auto)
	cfg.save(RUTA_GUARDADO)


func cargar() -> void:
	if sin_guardado:
		return
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_GUARDADO) != OK:
		return
	piso = clampi(cfg.get_value("partida", "piso", 1), 1, mapa.pisos)
	tope_subida = clampi(cfg.get_value("partida", "tope_subida", mapa.pisos), 1, mapa.pisos)
	piso_record = cfg.get_value("partida", "piso_record", piso)
	nivel = maxi(1, cfg.get_value("partida", "nivel", 1))
	experiencia = cfg.get_value("partida", "experiencia", 0)
	oro = cfg.get_value("partida", "oro", 0)
	subir_al_ganar = cfg.get_value("opciones", "subir_al_ganar", true)
	bajar_al_perder = cfg.get_value("opciones", "bajar_al_perder", true)
	habilidades_auto = cfg.get_value("opciones", "habilidades_auto", true)
