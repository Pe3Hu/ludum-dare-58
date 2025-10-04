class_name Island
extends Node2D


@export var world: World
@export var resource: IslandResource

@onready var gatekeeper_scene = load("res://entities/unit/gatekeeper/gatekeeper.tscn")
@onready var gatekeepers: Node2D = $Gatekeepers

var robbers: Array[Robber]


func _ready() -> void:
	init_gatekeepers()
	
func init_gatekeepers() -> void:
	for gatekeeper_resource in resource.gatekeepers:
		add_gatekeeper(gatekeeper_resource)
	
func add_gatekeeper(gatekeeper_resource_: GatekeeperResource) -> void:
	var gatekeeper = gatekeeper_scene.instantiate()
	var local_position = world.level_1.grass_tilemap.map_to_local(gatekeeper_resource_.spawn_coord)
	gatekeeper.position = world.level_1.grass_tilemap.to_global(local_position)
	gatekeeper.level = world.level_1
	gatekeeper.resource = gatekeeper_resource_
	gatekeepers.add_child(gatekeeper)
	
func update_units() -> void:
	for robber_resource in resource.robbers:
		for robber in world.robbers.get_children():
			if robber.resource == robber_resource:
				robbers.append(robber)
				robber.island = self
				
				if robbers.size() == resource.robbers.size():
					return
