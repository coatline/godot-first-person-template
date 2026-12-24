extends NodeState
class_name CrouchMovementState

@export var state_machine: MovementStateMachine
@export var walk_state: WalkMovementState

@export var crouching_movement_speed: float = 2.0
@export var crouch_transition_speed = 8.0
@export var crouch_height = 0.45
@export var collision_shape : CollisionShape3D
@export var acceleration: float = 16.0

var body: CharacterBody3D

func _ready() -> void:
	state_machine.target_height = crouch_height
	body = state_machine.body

func enter() -> void:
	state_machine.target_height = crouch_height
	state_machine.jumped.connect(_on_jump)

func physics_update(delta: float) -> void:
	state_machine.move_by_current_input(crouching_movement_speed, acceleration, delta)

	if state_machine.is_trying_to_crouch == false or state_machine.is_on_floor == false:
		state_machine.switch_to_walking_state()

func exit():
	state_machine.jumped.disconnect(_on_jump)

func _on_jump() -> void:
	state_machine.try_set_state(walk_state)
