extends ActorHead
class_name PlayerHead

@export var movement_state_machine: MovementStateMachine

@export var sprint_state: SprintMovementState
@export var walk_state: WalkMovementState

@export var mouse_sensitivity: float = 0.5
@export var min_angle: float = -80.0
@export var max_angle: float = 90.0
@export var camera: Camera3D
@export var sprint_lean: float = 2.0
@export var slide_roll: float = 4.0
@export var gamepad_look_speed: float = 65.0

const SPRINT_FOV_BOOST: float = 20.0

var look_rot: Vector2 = Vector2.ZERO
var x_inverted: bool = false
var y_inverted: bool = false
var base_fov: float = 75.0
var current_fov: float = 75.0
var current_lean: float = 0.0
var current_roll: float = 0.0

func _ready() -> void:
	look_rot.y = rotation_degrees.y
	SettingsSaveManager.mouse_sensitivity_changed.connect(apply_mouse_sensitivity)
	SettingsSaveManager.fov_changed.connect(apply_fov)
	SettingsSaveManager.camera_y_inverted_changed.connect(apply_y_inverted)
	SettingsSaveManager.camera_x_inverted_changed.connect(apply_x_inverted)
	apply_mouse_sensitivity(SettingsSaveManager.mouse_sensitivity)
	apply_fov(SettingsSaveManager.fov)
	apply_x_inverted(SettingsSaveManager.camera_x_inverted)
	apply_y_inverted(SettingsSaveManager.camera_y_inverted)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func do_mouse_input(mouse_delta: Vector2) -> void:
	mouse_delta *= mouse_sensitivity * 0.5
	look_rot.y -= mouse_delta.x * (-1.0 if x_inverted else 1.0)
	look_rot.x -= mouse_delta.y * (-1.0 if y_inverted else 1.0)
	look_rot.x = clampf(look_rot.x, min_angle, max_angle)

func do_stick_input(stick_delta: Vector2) -> void:
	if stick_delta.length() > 0.15:
		stick_delta *= gamepad_look_speed * get_process_delta_time()
		look_rot.y -= stick_delta.x * (-1.0 if x_inverted else 1.0)
		look_rot.x -= stick_delta.y * (-1.0 if y_inverted else 1.0)
		look_rot.x = clampf(look_rot.x, min_angle, max_angle)

func _physics_process(_delta: float) -> void:
	move_camera(_delta)

func move_camera(delta: float) -> void:
	var horizontal_speed: float = Vector3(character_body_3d.velocity.x, 0.0, character_body_3d.velocity.z).length()
	var speed_range: float = sprint_state.sprinting_movement_speed - walk_state.walking_movement_speed
	var speed_boost_ratio: float = 0.0
	
	if speed_range > 0.0:
		speed_boost_ratio = clampf((horizontal_speed - walk_state.walking_movement_speed) / speed_range, 0.0, 1.0)
	
	var target_lean: float = 0.0
	
	var sliding: bool = movement_state_machine.current_state is SlideMovementState
	
	current_lean = lerpf(current_lean, target_lean, delta * 8.0)
	var target_roll: float = 0.0
	
	if sliding:
		var move_dir: Vector3 = movement_state_machine.get_horizontal_velocity()
		
		if move_dir.length() > 0.5:
			move_dir = move_dir.normalized()
			var view_dir: Vector3 = -global_transform.basis.z
			view_dir.y = 0.0
			view_dir = view_dir.normalized()
			var signed_angle: float = atan2(view_dir.z * move_dir.x - view_dir.x * move_dir.z, view_dir.dot(move_dir))
			target_roll = slide_roll * (absf(signed_angle) / PI) * signf(signed_angle)
	elif speed_boost_ratio > 0.0:
		target_lean = sprint_lean * 2.0 * speed_boost_ratio * (SettingsSaveManager.sprint_fov_boost_intensity / 100.0)
	
	current_roll = lerpf(current_roll, target_roll, delta * 8.0)
	rotation_degrees.x = look_rot.x + current_lean
	rotation_degrees.y = look_rot.y
	rotation_degrees.z = current_roll
	_update_fov(delta, speed_boost_ratio)

func apply_fov(value: float) -> void:
	base_fov = value
	current_fov = value
	camera.fov = value

func _update_fov(delta: float, speed_boost_ratio: float) -> void:
	var target_fov: float = base_fov + SPRINT_FOV_BOOST * speed_boost_ratio * (SettingsSaveManager.sprint_fov_boost_intensity / 100.0)
	current_fov = lerpf(current_fov, target_fov, delta * 8.0)
	camera.fov = current_fov

func apply_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = remap(value, 0.0, 100.0, 0.05, 1.0)

func apply_y_inverted(value: bool) -> void:
	y_inverted = value

func apply_x_inverted(value: bool) -> void:
	x_inverted = value
