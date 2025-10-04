class_name IslandResource
extends Resource


var archipelago: ArchipelagoResource
var player: PlayerResource

var robbers: Array[RobberResource]
var gatekeepers: Array[GatekeeperResource]
var available_gatekeepers: Array[GatekeeperResource]
var occupied_gatekeepers: Array[GatekeeperResource]
var grass_coords: Array[Vector2i]
var available_coords: Array[Vector2i]
var occupied_coords: Array[Vector2i]

var center_coord: Vector2i

var index: int


func _init(archipelago_: ArchipelagoResource) -> void:
	archipelago = archipelago_
	index = archipelago.islands.size()
	
	center_coord = Vector2i.ONE * (archipelago.ocean.ISLAND_TILE_RADIUS * 2 + 1)
	center_coord.x += (archipelago.ocean.ISLAND_TILE_RADIUS * 2 + 1 + archipelago.ocean.ARCHIPELAGO_ISLAND_TILE_GAP) * index
	center_coord.y += (archipelago.ocean.ISLAND_TILE_RADIUS * 2 + 1 + archipelago.ocean.ARCHIPELAGO_ISLAND_TILE_GAP) * archipelago.index
	
	init_grass_coords()
	add_available_coord_for_robbers()
	
func init_grass_coords() -> void:
	var current_ring_coords = [center_coord]
	var visited_coords = [center_coord]
	var directions = []
	directions.append_array(archipelago.ocean.LINEAR_DIRECTIONS)
	directions.append_array(archipelago.ocean.DIAGONAL_DIRECTIONS)
	
	for _i in archipelago.ocean.ISLAND_TILE_RADIUS:
		var last_ring_coords = current_ring_coords.duplicate()
		current_ring_coords.clear()
		
		for coord in last_ring_coords:
			for direction in directions:
				var adjacent_coord = coord + direction
				
				if !visited_coords.has(adjacent_coord) and !current_ring_coords.has(adjacent_coord):
					current_ring_coords.append(adjacent_coord)
		
		visited_coords.append_array(current_ring_coords)
	
	grass_coords.append_array(visited_coords)
	
func add_available_coord_for_robbers() -> void:
	var player_coord = Vector2i(center_coord)
	player_coord.y -= archipelago.ocean.ISLAND_TILE_RADIUS - 1
	var current_coord_row = [player_coord]
	var row_counter = 3
	var visited_coords = [player_coord]
	var directions = [Vector2i(1, 1), Vector2i(-1, 1)]
	
	for _i in row_counter:
		var last_coord_row = current_coord_row.duplicate()
		current_coord_row.clear()
		
		for coord in last_coord_row:
			for direction in directions:
				var adjacent_coord = coord + direction
				
				if !visited_coords.has(adjacent_coord) and !current_coord_row.has(adjacent_coord):
					current_coord_row.append(adjacent_coord)
		
		visited_coords.append_array(current_coord_row)
	
	available_coords.append_array(visited_coords)
	
func add_available_coord_for_gatekeepers() -> void:
	available_coords.clear()
	var directions = [Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1)]
	
	for direction in directions:
		var coord = center_coord + direction * (archipelago.ocean.ISLAND_TILE_RADIUS - archipelago.ocean.GATEKEEPER_TILE_OFFSET)
		available_coords.append(coord)
	
func occupy_cell(is_random_: bool) -> Variant:
	if available_coords.is_empty(): return null
	
	var cell = available_coords.front()
	
	if is_random_:
		cell = available_coords.pick_random()
	
	available_coords.erase(cell)
	occupied_coords.append(cell)
	return cell
	
func add_robber() -> void:
	var robber = RobberResource.new(self)
	robbers.append(robber)
	archipelago.ocean.robbers.append(robber)
	robber.spawn_coord = occupy_cell(true)
	robber.face_index = archipelago.ocean.get_rnd_robber_face_index()
	
func init_gatekeepers() -> void:
	add_available_coord_for_gatekeepers()
	var face_indexs = [0, 1, 0]
	
	for face_index in face_indexs:
		add_gatekeeper(face_index)
	
	available_gatekeepers.append_array(gatekeepers)
	
func add_gatekeeper(face_index_: int) -> void:
	var gatekeeper = GatekeeperResource.new(self)
	gatekeeper.spawn_coord = occupy_cell(false)
	gatekeepers.append(gatekeeper)
	archipelago.ocean.gatekeepers.append(gatekeeper)
	gatekeeper.face_index = face_index_
	
