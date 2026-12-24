extends CharacterBody3D
class_name Player

@export var mode_manager: PlayerModeManager
@export var object_holder: ObjectHolder
@export var health: Health

@export var movement_state_machine: MovementStateMachine
@export var player_controller: PlayerController
@export var stamina_component: StaminaComponent
@export var walk_movement_state: WalkMovementState

@export var registered_object: RegisteredObject
@export var player_head: PlayerHead

# for outside classes to find
@export var interactor: Interactor

var pos:
	get():
		return global_position
	set(val):
		velocity = Vector3.ZERO
		global_position = val

func _ready() -> void:
	health.died.connect(_died)

func knock_back(direction: Vector3, force: float) -> void:
	velocity += direction * force

func _died() -> void:
	object_holder.try_drop(velocity.length() * 0.1)
	process_mode = Node.PROCESS_MODE_DISABLED

	movement_state_machine.is_trying_to_crouch = false
	movement_state_machine.is_trying_to_sprint = false

	movement_state_machine.try_set_state(walk_movement_state)

	movement_state_machine.move_input = Vector2.ZERO
	player_head.rotation_degrees.x = 30

func respawn(pos: Vector3) -> void:
	velocity = Vector3.ZERO
	global_position = pos
	player_controller.sprint_toggled = false
	mode_manager.set_mode(PlayerModeManager.Mode.DEFAULT)
	movement_state_machine.try_set_state(walk_movement_state)
	movement_state_machine.do_crouch(100)
	health.respawn()

	process_mode = Node.PROCESS_MODE_INHERIT
	stamina_component.restore_full()
	player_head.rotation_degrees.x = 0

func get_save_data() -> Dictionary:
	var dict = registered_object.get_save_data()
	dict["global_position"] = global_position
	dict["velocity"] = velocity
	dict["body_rotation"] = rotation_degrees
	dict["head_rotation"] = player_head.rotation_degrees
	return dict

func load_save_data(save_data: Dictionary):
	registered_object.load_save_data(save_data)

	global_position = save_data["global_position"]
	rotation_degrees = save_data["body_rotation"]
	player_head.rotation_degrees = save_data["head_rotation"]

	player_head.look_rot.x = player_head.rotation_degrees.x
	player_head.look_rot.y = player_head.rotation_degrees.y

	velocity = save_data["velocity"]
