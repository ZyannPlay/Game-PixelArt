extends Node2D
## Genera el escenario sin fin por trozos ("chunks") a medida que el héroe avanza,
## y borra los que quedan atrás. Cada trozo usa una semilla propia, así que el
## mismo mundo se repite igual con la misma `semilla`.

const TILE := 16
const ANCHO_CHUNK := 16  # en baldosas (16 * 16 = 256 px)
const FILA_PASTO := 6  # fila de baldosas donde está la superficie (y = 96 px)
const FILAS_TIERRA := 3
## Dónde se ve el héroe dentro de la pantalla (px desde el borde izquierdo).
const HEROE_EN_PANTALLA := 72.0

const DECORACIONES := [
	preload("res://assets/arbol.png"),
	preload("res://assets/arbusto.png"),
	preload("res://assets/roca.png"),
]

@export var semilla := 20261218

@onready var suelo: TileMapLayer = $Suelo
@onready var decoracion: Node2D = $Decoracion
@onready var heroe: Node2D = $Heroe
@onready var camara: Camera2D = $Camara

var _chunks := {}  # índice -> Node2D con su decoración


func _ready() -> void:
	suelo.tile_set = _crear_tileset()
	heroe.position = Vector2(HEROE_EN_PANTALLA, FILA_PASTO * TILE + 1)
	_process(0.0)


func _process(_delta: float) -> void:
	camara.position = Vector2(roundf(heroe.position.x - HEROE_EN_PANTALLA), 0)
	var ancho_chunk_px := TILE * ANCHO_CHUNK
	var ancho_vista := get_viewport_rect().size.x
	var primero := floori(camara.position.x / ancho_chunk_px) - 1
	var ultimo := floori((camara.position.x + ancho_vista) / ancho_chunk_px) + 1
	for i in range(primero, ultimo + 1):
		if not _chunks.has(i):
			_generar_chunk(i)
	for i in _chunks.keys():
		if i < primero:
			_borrar_chunk(i)


func _generar_chunk(indice: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([semilla, indice])
	var x0 := indice * ANCHO_CHUNK
	for x in range(x0, x0 + ANCHO_CHUNK):
		# Baldosas: 0 pasto, 1 pasto con flores, 2 tierra, 3 tierra con piedra.
		suelo.set_cell(Vector2i(x, FILA_PASTO), 0, Vector2i(1 if rng.randf() < 0.2 else 0, 0))
		for y in range(1, FILAS_TIERRA + 1):
			suelo.set_cell(Vector2i(x, FILA_PASTO + y), 0, Vector2i(3 if rng.randf() < 0.1 else 2, 0))

	var nodo := Node2D.new()
	nodo.name = "Chunk%d" % indice
	decoracion.add_child(nodo)
	for _i in rng.randi_range(1, 4):
		var textura: Texture2D = DECORACIONES[rng.randi_range(0, DECORACIONES.size() - 1)]
		var sprite := Sprite2D.new()
		sprite.texture = textura
		sprite.centered = false
		sprite.position = Vector2(
			x0 * TILE + rng.randi_range(0, ANCHO_CHUNK * TILE - textura.get_width()),
			FILA_PASTO * TILE + 2 - textura.get_height()
		)
		nodo.add_child(sprite)
	_chunks[indice] = nodo


func _borrar_chunk(indice: int) -> void:
	var x0 := indice * ANCHO_CHUNK
	for x in range(x0, x0 + ANCHO_CHUNK):
		for y in range(0, FILAS_TIERRA + 1):
			suelo.erase_cell(Vector2i(x, FILA_PASTO + y))
	_chunks[indice].queue_free()
	_chunks.erase(indice)


func _crear_tileset() -> TileSet:
	var fuente := TileSetAtlasSource.new()
	fuente.texture = preload("res://assets/suelo.png")
	fuente.texture_region_size = Vector2i(TILE, TILE)
	for i in fuente.texture.get_width() / TILE:
		fuente.create_tile(Vector2i(i, 0))
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_source(fuente, 0)
	return tileset
