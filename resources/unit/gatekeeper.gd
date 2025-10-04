class_name GatekeeperResource
extends UnitResource


var pretend_robbers: Array[RobberResource]

var face_index: int


func add_robber(robber_: RobberResource) -> void:
	pretend_robbers.append(robber_)
	
	if robber_.island.archipelago.ocean.GATEKEEPER_ROBBER_LIMIT <= pretend_robbers.size():
		robber_.island.occupied_gatekeepers.append(self)
		robber_.island.available_gatekeepers.erase(self)
