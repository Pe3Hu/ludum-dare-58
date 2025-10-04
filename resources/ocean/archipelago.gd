class_name ArchipelagoResource
extends Resource


var ocean: OceanResource
var islands: Array[IslandResource]

var center_coord: Vector2i

var index: int


func _init(ocean_: OceanResource) -> void:
	ocean = ocean_
	index = ocean.archipelagos.size()
	
	init_islands()
	
func init_islands() -> void:
	for _i in ocean.ARCHIPELAGO_ISLAND_COUNTER:
		add_island()
	
func add_island() -> void:
	var island = IslandResource.new(self)
	islands.append(island)
	ocean.grass_coords.append_array(island.grass_coords)
