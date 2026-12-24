extends NodeState
class_name SprintMovementState

@export var walk_state: WalkMovementState
@export var crouch_state: CrouchMovementState

@export var stamina_component: StaminaComponent
@export var state_machine: MovementStateMachine
@export var sprint_stamina_cost: float = 1.0
@export var sprinting_movement_speed: float = 10.0
@export var acceleration: float = 16.0
@export var sprint_jump_stamina_cost: float = 0.2

var body: CharacterBody3D

func _ready() -> void:
	body = state_machine.body

func enter() -> void:
	state_machine.target_height = state_machine.standing_height
	state_machine.jumped.connect(_on_jump)
	stamina_component.stamina_depleted.connect(_on_stamina_depleted)

func physics_update(delta: float) -> void:
	state_machine.move_by_current_input(sprinting_movement_speed, acceleration, delta)
	
	if state_machine.is_on_floor:
		stamina_component.consume(sprint_stamina_cost * delta)
	
	if state_machine.is_trying_to_crouch:
		state_machine.switch_to_crouch_state()
	elif state_machine.is_trying_to_sprint == false:
		state_machine.try_set_state(walk_state)

func exit():
	state_machine.jumped.disconnect(_on_jump)
	stamina_component.stamina_depleted.disconnect(_on_stamina_depleted)

func _on_stamina_depleted() -> void:
	state_machine.try_set_state(walk_state)

func _on_jump() -> void:
	stamina_component.consume(sprint_jump_stamina_cost)
