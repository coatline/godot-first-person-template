extends Node
class_name PlayerController

@export var player: Player
@export var player_head: PlayerHead

@export var mode_manager: PlayerModeManager
@export var object_holder: ObjectHolder
@export var movement_state_machine: MovementStateMachine
@export var stamina_component: StaminaComponent

@export var interactor: Interactor

var sprint_toggled: bool

func _ready() -> void:
	stamina_component.stamina_depleted.connect(_stamina_depleted)

func _process(_delta: float) -> void:
	var mask: int = mode_manager.current_mask
	
	if mask & ActorControls.MOVE:
		var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		movement_state_machine.set_inputs(input_dir)

	if mask & ActorControls.LOOK:
		pass

	if mask & ActorControls.JUMP:
		if Input.is_action_just_pressed("jump"):
			movement_state_machine.try_jump()

	if mask & ActorControls.SPRINT:
		_update_sprint()

	if mask & ActorControls.CROUCH:
		if Input.is_action_pressed("crouch"):
			movement_state_machine.is_trying_to_crouch = true
		elif Input.is_action_just_released("crouch"):
			movement_state_machine.is_trying_to_crouch = false

	if mask & ActorControls.USE:
		if Input.is_action_just_pressed("use_item"):
			object_holder.try_use(_delta, true, false)
		elif Input.is_action_just_released("use_item"):
			object_holder.try_use(_delta, false, true)
		elif Input.is_action_pressed("use_item"):
			object_holder.try_use(_delta, false, false)
	
	if mask & ActorControls.DROP:
		if Input.is_action_just_pressed("drop_item"):
				object_holder.start_throw()
		elif Input.is_action_just_released("drop_item"):
			object_holder.end_throw()
	
	if mask & ActorControls.INTERACT:
		if Input.is_action_just_pressed("interact"):
			(interactor as PlayerInteractor).try_interact()

# Camera inputs
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player_head.do_mouse_input(event.relative)
	elif event is InputEventJoypadMotion:
		var stick: Vector2 = Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
		player_head.do_stick_input(stick)

func _update_sprint() -> void:
	var use_toggle: bool = SettingsSaveManager.toggle_sprint
	var want_to_sprint: bool = false
	
	if use_toggle:
		if Input.is_action_just_pressed("sprint"):
			sprint_toggled = !sprint_toggled

		if Input.is_action_just_released("move_forward"):
			sprint_toggled = false

		want_to_sprint = sprint_toggled and Input.is_action_pressed("move_forward")
	else:
		want_to_sprint = Input.is_action_pressed("sprint") and Input.is_action_pressed("move_forward")
	
	if want_to_sprint:
		movement_state_machine.is_trying_to_sprint = true
	else:
		movement_state_machine.is_trying_to_sprint = false

func _stamina_depleted() -> void:
	sprint_toggled = false

func get_facing_rotation() -> Vector3:
	return player_head.global_rotation
