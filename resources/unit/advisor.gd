class_name AdvisorResource
extends Resource


var unit: UnitResource
var preferred_gatekeeper: GatekeeperResource


func _init(unit_: UnitResource) -> void:
	unit = unit_
	
func choose_gatekeeper() -> void:
	preferred_gatekeeper = unit.island.available_gatekeepers.pick_random()
	preferred_gatekeeper.add_robber(unit)
