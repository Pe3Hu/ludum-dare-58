class_name World 
extends Node


@onready var robber_scene = load("res://entities/unit/robber/robber.tscn")
@onready var island_scene = load("res://entities/island/island.tscn")

@onready var level_1: Level = $Level1
@onready var robbers: Node2D = $Robbers
@onready var islands: Node2D = $Islands
@onready var player: Player = $Player
@onready var phantom_camera: PhantomCamera2D = $PhantomCamera2D

@onready var ocean_resource: OceanResource = OceanResource.new()

@export var menu: Menu


@export var player_speed: float = 160
@export var robber_speed: float = 120

@export var is_pause: bool = true
@export var is_map_generated: bool = false
@export var is_win: bool = false


func _ready() -> void:
	#level_1.init_cells()
	player.resource = ocean_resource.player
	reset()
	
func reset() -> void:
	is_pause = false
	is_map_generated = true
	is_win = false
	level_1.init_cells()
	init_player_start_position()
	init_islands()
	init_robbers()
	
	update_island_units()
	let_robbers_follow_gatekeeper()
	
func init_player_start_position() -> void:
	var cell_coord = player.resource.spawn_coord
	var local_position = level_1.grass_tilemap.map_to_local(cell_coord)
	player.position = level_1.grass_tilemap.to_global(local_position)
	player.visible = true
	
func init_robbers() -> void:
	while robbers.get_child_count() > 0:
		var child = robbers.get_child(0)
		robbers.remove_child(child)
		child.queue_free()
	
	for robber_resource in ocean_resource.robbers:
		add_robber(robber_resource)
	
func add_robber(robber_resource_: RobberResource) -> void:
	var robber = robber_scene.instantiate()
	var local_position = level_1.grass_tilemap.map_to_local(robber_resource_.spawn_coord)
	robber.position = level_1.grass_tilemap.to_global(local_position)
	robber.resource = robber_resource_
	robber.level = level_1
	robbers.add_child(robber)
	
func init_islands() -> void:
	while islands.get_child_count() > 0:
		var child = islands.get_child(0)
		islands.remove_child(child)
		child.queue_free()
	
	for archipelago in ocean_resource.archipelagos:
		for island_resource in archipelago.islands:
			add_island(island_resource)
	
func add_island(island_resource_: IslandResource) -> void:
	var island = island_scene.instantiate()
	island.world = self
	island.resource = island_resource_
	islands.add_child(island)
	
func update_island_units() -> void:
	for island in islands.get_children():
		island.update_units()
	
func let_robbers_follow_gatekeeper() -> void:
	for robber in robbers.get_children():
		robber.follow_gatekeeper()
	
func _input(event) -> void:
	if event is InputEventKey:
		if event.is_pressed():
			match event.keycode:
				KEY_ESCAPE:
					get_tree().quit()
					#if is_pause:
						#if is_map_generated:
							#menu.continue_gameplay()
					#else:
						#menu.set_on_pause()
