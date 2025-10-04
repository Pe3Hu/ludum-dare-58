class_name OceanResource
extends Resource


const LINEAR_DIRECTIONS = [
	Vector2i( 0,-1),
	Vector2i( 1, 0),
	Vector2i( 0, 1),
	Vector2i(-1, 0)
	]
const DIAGONAL_DIRECTIONS = [
	Vector2i( 1,-1),
	Vector2i( 1, 1),
	Vector2i(-1, 1),
	Vector2i(-1,-1)
]

const TILE_PIXEL_SIZE = Vector2i(16, 16)

const OCEAN_ARCHIPELAGO_COUNTER = 3
const ARCHIPELAGO_ISLAND_COUNTER = 3
const ARCHIPELAGO_ISLAND_TILE_GAP = 5
const ISLAND_TILE_RADIUS = 7
const ISLAND_ROBBER_COUNTER = 10
const ROBBER_FACE_OPTIONS = 35
const GATEKEEPER_ROBBER_LIMIT = 4
const GATEKEEPER_TILE_OFFSET = 3
#const ARCHIPELAGO_TILE_RADIUS = 3

var archipelagos: Array[ArchipelagoResource]
var robbers: Array[RobberResource]
var gatekeepers: Array[GatekeeperResource]
var grass_coords: Array[Vector2i]
var robber_face_indexs: Array[int]

var player: PlayerResource

var water_sprite_size: Vector2


func _init() -> void:
	init_archipelagos()
	init_untis()
	
	start_next_round()
	
func init_archipelagos() -> void:
	for _i in OCEAN_ARCHIPELAGO_COUNTER:
		add_archipelago()
	
	calc_water_sprite_size()
	
func add_archipelago() -> void:
	var archipelago = ArchipelagoResource.new(self)
	archipelagos.append(archipelago)
	
func calc_water_sprite_size() -> void:
	var last_island = archipelagos.back().islands.back()
	water_sprite_size = Vector2(last_island.center_coord)
	water_sprite_size += Vector2.ONE * (ISLAND_TILE_RADIUS + ARCHIPELAGO_ISLAND_TILE_GAP)
	water_sprite_size *= Vector2(TILE_PIXEL_SIZE)
	
func init_untis() -> void:
	init_player()
	init_robbers()
	init_gatekeepers()
	
func init_player() -> void:
	var initial_island_index = ARCHIPELAGO_ISLAND_COUNTER * 0.5
	var initial_island = archipelagos[0].islands[initial_island_index]
	player = PlayerResource.new(initial_island)
	player.spawn_coord = initial_island.occupy_cell(false)
	
func init_robbers() -> void:
	for island in archipelagos[0].islands:
		var robber_counter = int(ISLAND_ROBBER_COUNTER)
		
		if player.island == island:
			robber_counter -= 1
		
		for _i in robber_counter:
			island.add_robber()
	
func get_rnd_robber_face_index() -> int:
	if robber_face_indexs.is_empty():
		for _i in ROBBER_FACE_OPTIONS:
			robber_face_indexs.append(_i)
		
		robber_face_indexs.shuffle()
	
	return robber_face_indexs.pop_back()
	
func init_gatekeepers() -> void:
	for archipelago in archipelagos:
		for island in archipelago.islands:
			island.init_gatekeepers()
	
func start_next_round() -> void:
	let_robbers_choose_gatekeeper()
	
func let_robbers_choose_gatekeeper() -> void:
	for robber in robbers:
		robber.advisor.choose_gatekeeper()
