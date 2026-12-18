extends Node2D
## Nodo "Combate": dirige los pisos, las hordas, el jefe y las peleas.
##
## Ciclo de un piso:  anuncio del piso -> horda 1 -> ... -> horda N -> jefe -> piso completado.
## Entre horda y horda el héroe camina; los enemigos aparecen fuera de la pantalla por la
## derecha y la pelea empieza cuando el héroe llega a ellos.
## Pelea: el héroe golpea al primer enemigo de la fila y solo ese le devuelve los golpes.
## Las habilidades las lanza el juego (modo Auto) o el jugador (modo Manual, teclas 1 y 2).

signal anuncio(titulo: String, subtitulo: String, color: Color)
signal fundido(duracion: float)  ## La interfaz oscurece la pantalla y vuelve.
signal horda_cambio
signal jefe_aparecio(enemigo: Enemigo)
signal habilidad_usada(habilidad: DatosHabilidad)

enum Estado { ANUNCIO, CAMINANDO, PELEANDO, FIN }

## Distancia (px) desde el héroe a la que aparece cada horda: justo fuera de la pantalla.
const DISTANCIA_APARICION := 190.0
const SEPARACION_ENEMIGOS := 24.0
## Hueco entre el héroe y el enemigo cuando se paran a pelear.
const HUECO_PELEA := 6.0
## Vida que recupera el héroe por segundo mientras camina (fracción de la vida máxima).
const REGENERACION := 0.03
const COLOR_PISO := Color("ffffff")
const COLOR_JEFE := Color("ff6b6b")
const COLOR_VICTORIA := Color("ffd84a")
const COLOR_DERROTA := Color("ff6b6b")
const COLOR_NIVEL := Color("ffd84a")

@onready var heroe: Heroe = $"../Heroe"
@onready var camara: Camera2D = $"../Camara"

var estado := Estado.ANUNCIO
## Horda actual, desde 1. Cuando vale total_hordas + 1 toca el jefe.
var horda := 1
var total_hordas := 3
var enemigos: Array[Enemigo] = []
var jefe: Enemigo
var heroe_c: CombatienteHeroe
## Segundos que faltan para poder usar cada habilidad (por id).
var recargas := {}
var _habilidad_pedida: DatosHabilidad
var jefe_anunciado := false
var _regen_acumulada := 0.0
var _efectos: Node2D
var _enemigos_nodo: Node2D
var _tween_sacudida: Tween
var _ultimo_nombre_habilidad := -10.0


func _ready() -> void:
	_enemigos_nodo = Node2D.new()
	_enemigos_nodo.name = "Enemigos"
	add_child(_enemigos_nodo)
	_efectos = Node2D.new()
	_efectos.name = "Efectos"
	_efectos.z_index = 20
	add_child(_efectos)

	heroe_c = CombatienteHeroe.new()
	heroe_c.name = "Combatiente"
	heroe.add_child(heroe_c)
	heroe_c.configurar(heroe, heroe.get_node("Sprite"), _efectos)
	heroe_c.actualizar_estadisticas(true)
	heroe_c.murio.connect(_al_morir_heroe)
	heroe_c.golpeado.connect(func(_d: int, critico: bool): if critico: sacudir(2.0))

	for hab in Progreso.clase.habilidades:
		recargas[hab.id] = 0.0
	Progreso.subio_nivel.connect(_al_subir_nivel)
	_iniciar_piso.call_deferred()


# --- Pisos y hordas ----------------------------------------------------------------

func _iniciar_piso() -> void:
	estado = Estado.ANUNCIO
	horda = 1
	total_hordas = Progreso.mapa.hordas_en_piso(Progreso.piso)
	jefe_anunciado = false
	jefe = null
	heroe_c.actualizar_estadisticas(true)
	horda_cambio.emit()
	anuncio.emit(Progreso.mapa.nombre, "Piso %d" % Progreso.piso, COLOR_PISO)
	heroe.caminando = true
	_preparar_horda()


func es_horda_de_jefe() -> bool:
	return horda > total_hordas


func _preparar_horda() -> void:
	var mapa := Progreso.mapa
	var piso := Progreso.piso
	var x := heroe.position.x + DISTANCIA_APARICION
	var fichas: Array[DatosEnemigo] = []
	if es_horda_de_jefe():
		# El jefe viene escoltado a partir del piso 4.
		fichas.append(mapa.jefe)
		if piso >= 4:
			fichas.append(mapa.enemigos.pick_random())
	else:
		# Más enemigos por horda en pisos altos y en las últimas hordas del piso.
		var maximo := clampi(1 + (piso + horda) / 4, 1, mapa.enemigos_max)
		for i in randi_range(maxi(1, maximo - 1), maximo):
			fichas.append(mapa.enemigos.pick_random())
	for ficha in fichas:
		var e := Enemigo.new()
		var es_jefe := ficha == mapa.jefe and es_horda_de_jefe() and jefe == null
		e.preparar(ficha, mapa, piso, es_jefe, _efectos)
		x += e.ancho() / 2.0
		e.position = Vector2(roundf(x), heroe.position.y - ficha.altura)
		x += e.ancho() / 2.0 + SEPARACION_ENEMIGOS - 16
		_enemigos_nodo.add_child(e)
		e.combatiente.murio.connect(_al_morir_enemigo.bind(e))
		e.combatiente.golpeado.connect(_al_golpear_enemigo.bind(e))
		e.combatiente.reiniciar_ritmo(randf() * 0.5)
		enemigos.append(e)
		if es_jefe:
			jefe = e
	estado = Estado.CAMINANDO
	horda_cambio.emit()


func _piso_completado() -> void:
	estado = Estado.FIN
	heroe.caminando = false
	var era_ultimo := Progreso.piso == Progreso.mapa.pisos
	if era_ultimo:
		anuncio.emit("%s completado!" % Progreso.mapa.nombre, "Has vencido el ultimo piso", COLOR_VICTORIA)
	else:
		anuncio.emit("Piso completado!", _texto_siguiente_piso(), COLOR_VICTORIA)
	heroe_c.celebrar_nivel()
	await _esperar(2.2)
	Progreso.al_completar_piso()
	_iniciar_piso()


func _texto_siguiente_piso() -> String:
	var p := Progreso
	if p.subir_al_ganar and p.piso < p.mapa.pisos and p.piso < p.tope_subida:
		return "Subes al piso %d" % (p.piso + 1)
	if p.subir_al_ganar and p.piso >= p.tope_subida and p.piso < p.mapa.pisos:
		return "Sube de nivel para avanzar"
	return "Repites el piso %d" % p.piso


func _al_morir_heroe() -> void:
	estado = Estado.FIN
	_habilidad_pedida = null
	var piso_nuevo := Progreso.piso_tras_perder()
	var sub := "Bajas al piso %d" % piso_nuevo if piso_nuevo < Progreso.piso else "Vuelves a intentarlo"
	anuncio.emit("Derrota", sub, COLOR_DERROTA)
	sacudir(3.0)
	await _esperar(1.8)
	fundido.emit(1.0)
	await _esperar(0.5)  # con la pantalla a oscuras
	for e in enemigos:
		e.queue_free()
	enemigos.clear()
	jefe = null
	Progreso.al_perder()
	await heroe_c.revivir()
	_iniciar_piso()


# --- Bucle ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	for id in recargas:
		recargas[id] = maxf(0.0, recargas[id] - delta)
	heroe_c.barra.mostrar = estado == Estado.PELEANDO or heroe_c.vida < heroe_c.vida_max

	match estado:
		Estado.CAMINANDO:
			_regenerar(delta)
			_decidir_habilidad_auto()
			_usar_habilidad_pendiente()
			if enemigos.is_empty():
				return
			var primero := enemigos[0]
			if jefe and not jefe_anunciado and primero.position.x - camara.position.x < 236:
				jefe_anunciado = true
				anuncio.emit("Jefe!", jefe.datos.nombre, COLOR_JEFE)
				jefe_aparecio.emit(jefe)
			if heroe.position.x >= _x_de_pelea(primero):
				heroe.caminando = false
				heroe.position.x = roundf(heroe.position.x)
				heroe_c.reiniciar_ritmo(heroe_c.cadencia * 0.6)
				estado = Estado.PELEANDO
		Estado.PELEANDO:
			_pelear(delta)


func _x_de_pelea(enemigo: Enemigo) -> float:
	return enemigo.position.x - enemigo.ancho() / 2.0 - 8.0 - HUECO_PELEA


func _pelear(delta: float) -> void:
	if enemigos.is_empty() or not heroe_c.esta_vivo():
		return
	var frente := enemigos[0]
	_decidir_habilidad_auto()
	if not heroe_c.ocupado:
		if not _usar_habilidad_pendiente() and heroe_c.toca_atacar(delta):
			heroe_c.atacar(frente.combatiente)
	if frente.combatiente.toca_atacar(delta):
		frente.combatiente.atacar(heroe_c)


func _regenerar(delta: float) -> void:
	if heroe_c.vida >= heroe_c.vida_max:
		return
	_regen_acumulada += heroe_c.vida_max * REGENERACION * delta
	if _regen_acumulada >= 1.0:
		var n := floori(_regen_acumulada)
		_regen_acumulada -= n
		heroe_c.vida = mini(heroe_c.vida_max, heroe_c.vida + n)
		heroe_c.vida_cambio.emit()


func _al_golpear_enemigo(_dano: int, critico: bool, e: Enemigo) -> void:
	if e.es_jefe or critico:
		sacudir(1.0 if not critico else 2.0)


func _al_morir_enemigo(e: Enemigo) -> void:
	enemigos.erase(e)
	Progreso.ganar(e.oro, e.experiencia)
	_mostrar_oro(e.position + Vector2(0, -e.ancho() - 6), e.oro)
	if e.es_jefe:
		sacudir(4.0)
		jefe = null
	if enemigos.is_empty():
		_horda_vencida()
	else:
		# Los que quedan se acercan saltando.
		var x := _x_de_pelea(enemigos[0])
		var desplazamiento := heroe.position.x - x
		for otro in enemigos:
			var t := create_tween()
			t.tween_property(otro, "position:x", otro.position.x + desplazamiento, 0.35) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		enemigos[0].combatiente.reiniciar_ritmo(0.0)


func _mostrar_oro(pos: Vector2, cantidad: int) -> void:
	await _esperar(0.35)  # después del último número de daño
	Efectos.numero(_efectos, pos, "+%d oro" % cantidad, Efectos.COLOR_ORO)


func _horda_vencida() -> void:
	if es_horda_de_jefe():
		_piso_completado()
		return
	horda += 1
	_preparar_horda()
	heroe.caminando = true


# --- Habilidades -----------------------------------------------------------------------

## Pide lanzar una habilidad (botón o tecla). Devuelve false si no se puede ahora.
func pedir_habilidad(indice: int) -> bool:
	var habs := Progreso.clase.habilidades
	if indice < 0 or indice >= habs.size():
		return false
	var hab := habs[indice]
	if not puede_usar(hab):
		return false
	_habilidad_pedida = hab
	return true


func puede_usar(hab: DatosHabilidad) -> bool:
	if recargas.get(hab.id, 0.0) > 0.0 or not heroe_c.esta_vivo() or estado == Estado.FIN:
		return false
	match hab.tipo:
		DatosHabilidad.Tipo.GOLPES:
			return estado == Estado.PELEANDO and not enemigos.is_empty()
		DatosHabilidad.Tipo.CURACION:
			return heroe_c.vida < heroe_c.vida_max
	return true


func fraccion_recarga(hab: DatosHabilidad) -> float:
	return recargas.get(hab.id, 0.0) / maxf(hab.recarga, 0.01)


func _decidir_habilidad_auto() -> void:
	if not Progreso.habilidades_auto or _habilidad_pedida:
		return
	for hab in Progreso.clase.habilidades:
		if not puede_usar(hab):
			continue
		match hab.uso_auto:
			DatosHabilidad.UsoAuto.SIEMPRE_EN_COMBATE:
				if estado == Estado.PELEANDO:
					_habilidad_pedida = hab
					return
			DatosHabilidad.UsoAuto.VIDA_BAJA:
				if heroe_c.fraccion_vida() < hab.umbral_vida:
					_habilidad_pedida = hab
					return


## Lanza la habilidad pedida si el héroe está libre. Devuelve true si la lanzó.
func _usar_habilidad_pendiente() -> bool:
	var hab := _habilidad_pedida
	if hab == null or heroe_c.ocupado:
		return false
	_habilidad_pedida = null
	if not puede_usar(hab):
		return false
	recargas[hab.id] = hab.recarga
	habilidad_usada.emit(hab)
	# Si hace poco salió otro nombre de habilidad, este va un poco más arriba.
	var ahora := Time.get_ticks_msec() / 1000.0
	var subir := 7.0 if ahora - _ultimo_nombre_habilidad < 0.8 else 0.0
	_ultimo_nombre_habilidad = ahora
	Efectos.numero(_efectos, heroe.position + Vector2(0, -34 - subir), hab.nombre, Efectos.COLOR_HABILIDAD)
	match hab.tipo:
		DatosHabilidad.Tipo.GOLPES:
			heroe_c.golpe_multiple(enemigos[0].combatiente, hab.golpes, hab.multiplicador)
		DatosHabilidad.Tipo.CURACION:
			heroe_c.pose_habilidad()
			heroe_c.curar(roundi(heroe_c.vida_max * hab.curacion))
	return true


# --- Varios ------------------------------------------------------------------------------

func _al_subir_nivel(nivel: int) -> void:
	heroe_c.actualizar_estadisticas()
	heroe_c.celebrar_nivel()
	Efectos.numero(_efectos, heroe.position + Vector2(0, -38), "Nivel %d!" % nivel, COLOR_NIVEL)


## Sacude la cámara unos píxeles.
func sacudir(fuerza: float) -> void:
	if _tween_sacudida:
		_tween_sacudida.kill()
	_tween_sacudida = create_tween()
	for i in 4:
		var f := fuerza * (1.0 - i / 4.0)
		_tween_sacudida.tween_property(camara, "offset",
			Vector2(randf_range(-f, f), randf_range(-f, f)).round(), 0.03)
	_tween_sacudida.tween_property(camara, "offset", Vector2.ZERO, 0.03)


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, false).timeout
