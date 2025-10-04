class_name Level
extends Node2D


@export var world: World
@export var camera_bounce_collision_shape: CollisionShape2D
@export var noise: FastNoiseLite
@export_range(1, 10, 1) var jump_cell_distance: int = 3


@onready var water_sprite: Sprite2D = $WaterSprite
@onready var grass_tilemap: TileMapLayer = $TileMapLayerGrass
@onready var rock_tilemap: TileMapLayer = $TileMapLayerRock
@onready var jump_cell: ColorRect = $JumpCell

const MAP_SIZE = Vector2i(40, 40)
const ISLAND_SIZE = Vector2i(9, 9)
const TILE_SIZE = Vector2(16, 16)
const WATER_SIZE = Vector2(64, 64)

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

var available_coords: Array[Vector2i]
var occupied_coords: Array[Vector2i]

var grass_coords: Array[Vector2i]

var island_in_archipelago: int = 5
var curret_archipelago_index: int = 0


func reset() -> void:
	rock_tilemap.clear()
	grass_tilemap.clear()
	
	available_coords.clear()
	occupied_coords.clear()
	grass_coords.clear()
	
func init_cells():
	#if true: return
	reset()
	
	grass_tilemap.set_cells_terrain_connect(world.ocean_resource.grass_coords, 0, 0)
	
	#water shader sprite stretching
	scale_water_spirte()
	
	#set camera limits
	resize_camera_collision_shape()
	
func set_coord_as_rock(coord_: Vector2i) -> void:
	rock_tilemap.set_cell(coord_, 0, Vector2(17, 17), 0)
	
func set_coord_as_grass(coord_: Vector2i) -> void:
	grass_tilemap.set_cell(coord_, 0, Vector2(0, 0), 0)
	
func scale_water_spirte() -> void:
	#water_sprite.scale = Vector2(MAP_SIZE) * TILE_SIZE / WATER_SIZE
	water_sprite.scale = world.ocean_resource.water_sprite_size / WATER_SIZE
	
func resize_camera_collision_shape() -> void:
	camera_bounce_collision_shape.shape.size = Vector2(MAP_SIZE) * TILE_SIZE 
	var camera_area = camera_bounce_collision_shape.get_parent()
	camera_area.position = Vector2(MAP_SIZE) * TILE_SIZE / 2
	
func occupy_cell(is_random_: bool) -> Variant:
	if available_coords.is_empty(): return null
	
	var cell = available_coords.front()
	
	if is_random_:
		cell = available_coords.pick_random()
	
	available_coords.erase(cell)
	occupied_coords.append(cell)
	return cell
	
func surround_coord_with_rocks(coord_: Variant) -> void:
	if coord_ == null: return
	
	coord_ = Vector2i(coord_)
	var current_coord_ring = [coord_]
	var ring_counter = 5
	var visited_coords = [coord_]
	var directions = []
	directions.append_array(LINEAR_DIRECTIONS)
	directions.append_array(DIAGONAL_DIRECTIONS)
	
	for _i in ring_counter:
		var last_coord_ring = current_coord_ring.duplicate()
		current_coord_ring.clear()
		
		for coord in last_coord_ring:
			for direction in directions:
				var adjacent_coord = coord + direction
				
				if !visited_coords.has(adjacent_coord) and !current_coord_ring.has(adjacent_coord):
					current_coord_ring.append(adjacent_coord)
		
		visited_coords.append_array(current_coord_ring)
	
	current_coord_ring = current_coord_ring.filter(func (a): return inside_map_check(a))
	
	for coord in current_coord_ring:
		set_coord_as_rock(coord)
	
	available_coords = available_coords.filter(func (a): return !visited_coords.has(a))
	
func inside_map_check(coord_: Vector2i) -> bool:
	if coord_.x < 0 or coord_.x > TILE_SIZE.x * 2 - 1 or coord_.y < 0 or coord_.y > TILE_SIZE.y  * 2  - 1: return false
	
	var tile_id = grass_tilemap.get_cell_tile_data(coord_)
	if tile_id == null: return false
	
	var flag = tile_id.get_custom_data("walkable")
	return flag
