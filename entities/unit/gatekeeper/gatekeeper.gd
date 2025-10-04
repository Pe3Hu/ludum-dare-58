class_name Gatekeeper
extends Unit


@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

var target_milestones: Array[Vector2]

var spawn_position: Vector2:
	set(value_):
		spawn_position = value_
		position = Vector2(spawn_position)
var return_position

enum State{IDLE, FOLLOW}
var current_state: State = State.IDLE:
	set(value_):
		current_state = value_
		
		if current_state == State.IDLE:
			$IdleTimer.start()

func _ready() -> void:
	$BodySprite.texture = load("res://assets/images/sprites/gatekeeper/" + str(resource.face_index) + ".png")
	
func _physics_process(_delta: float) -> void:
	if level.world.is_pause: 
		update_animation()
		return
	
	update_velocity() 
	move_and_slide()
	
	#Animate movement
	if current_state != State.IDLE:
		update_animation()
	else:
		if animations.is_playing():
			animations.stop()
	
func update_velocity() -> void:
	var current_agent_position = global_position
	
	match current_state:
		#stop movement in case IDLE state
		State.IDLE:
			velocity = Vector2.ZERO
			return
	
	var next_path_position = nav_agent.get_next_path_position()
	var new_velocity = current_agent_position.direction_to(next_path_position) * level.world.enemy_speed
	
	#Status change at the end of movement
	if nav_agent.is_navigation_finished():
		return_position = null
		current_state = State.IDLE
		return
	
	#Applying velocity
	if nav_agent.avoidance_enabled:
		nav_agent.set_velocity(new_velocity)
	else:
		_on_navigation_agent_2d_velocity_computed(new_velocity)
	
func _on_navigation_agent_2d_velocity_computed(safe_velocity_: Vector2) -> void:
	velocity = safe_velocity_
	
