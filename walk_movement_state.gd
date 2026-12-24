extends NodeState
class_name WalkMovementState

@export var sprint_state: SprintMovementState
@export var walking_movement_speed: float = 5.0
@export var acceleration: float = 16.0

@export var state_machine: MovementStateMachine

var body: CharacterBody3D

func _ready() -> void:
	body = state_machine.body

func enter() -> void:
	state_machine.target_height = state_machine.standing_height
	pass
	#state_machine.current_acceleration = acceleration
	#state_machine.current_movement_speed = walking_movement_speed

func physics_update(delta: float) -> void:
	state_machine.move_by_current_input(walking_movement_speed, acceleration, delta)
	
	if state_machine.is_trying_to_sprint:
		state_machine.try_set_state(sprint_state)
	elif state_machine.is_trying_to_crouch:
		state_machine.switch_to_crouch_state()
