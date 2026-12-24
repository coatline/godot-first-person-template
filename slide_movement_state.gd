extends NodeState
class_name SlideMovementState

signal entered

@export var slide_sound_player: AudioStreamPlayer3D
@export var slide_boost: float = 1
@export var slide_friction: float = 1.0
@export var slide_end_speed: float = 1.5
@export var slide_steer_acceleration: float = 1.5
@export var slide_stamina_cost: float = 0.4

@export var slide_height: float = 0.15

@export var walk_movement_state: WalkMovementState
@export var crouch_movement_state: CrouchMovementState

@export var state_machine: MovementStateMachine
@export var stamina_component: StaminaComponent

var body: CharacterBody3D

func _ready() -> void:
	body = state_machine.body
	state_machine.target_height = slide_height

func enter() -> void:
	state_machine.target_height = slide_height
	slide_sound_player.play()
	
	var slide_dir: Vector3 = state_machine.get_horizontal_velocity().normalized()
	body.velocity.x += slide_dir.x * slide_boost
	body.velocity.z += slide_dir.z * slide_boost
	
	entered.emit()
	
	if state_machine.jumped.is_connected(_on_jump) == false:
		state_machine.jumped.connect(_on_jump)
	
	stamina_component.consume(slide_stamina_cost)

func physics_update(delta: float) -> void:
	var horizontal: Vector3 = state_machine.get_horizontal_velocity()
	var speed: float = horizontal.length()
	
	if speed <= slide_end_speed:
		state_machine.try_set_state(crouch_movement_state)
		return
	
	if state_machine.is_trying_to_crouch == false or state_machine.is_on_floor == false:
		state_machine.switch_to_walking_state()
		return
	
	var slide_dir: Vector3 = horizontal.normalized()
	speed *= exp(-slide_friction * delta)
	body.velocity.x = slide_dir.x * speed
	body.velocity.z = slide_dir.z * speed
	
	var speed_factor: float = max((speed - slide_end_speed) / 5, 0.0)
	slide_sound_player.volume_db = SoundManager.volume_to_db(speed_factor)

	state_machine.move_by_current_input(horizontal.length(), slide_steer_acceleration, delta)

func exit() -> void:
	slide_sound_player.stop()
	if state_machine.jumped.is_connected(_on_jump):
		state_machine.jumped.disconnect(_on_jump)

func _on_jump() -> void:
	state_machine.switch_to_walking_state()
