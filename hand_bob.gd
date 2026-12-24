extends Node
class_name HandBob

@export var body: CharacterBody3D
@export var hand_node: Node3D
@export var amplitude: float = 0.1
@export var sway_amplitude: float = 0.04
@export var sway_rotation_amount: float = 1.0
@export var bob_amount: float = 0.02
@export var actor_bobber: ActorBobber

var starting_hand_position: Vector3
var intensity_scale: float = 1.0
var sway_offset: Vector3
var last_yaw: float
var look_velocity: float
var sway_rotation: Vector3

func _ready() -> void:
	starting_hand_position = hand_node.position
	#intensity_scale = SettingsSaveManager.head_bob_intensity / 100.0
	#SettingsSaveManager.head_bob_intensity_changed.connect(func(value: float): intensity_scale = value / 100.0)

func _physics_process(delta: float) -> void:
	var rot: Vector3 = _get_sway_rotation(delta)
	hand_node.position = starting_hand_position + _get_sway_offset(delta)
	hand_node.rotation = Vector3(0, rot.y, rot.z)

func _get_sway_offset(delta: float) -> Vector3:
	var target: Vector3 = Vector3.ZERO

	var velocity: Vector3 = body.velocity
	var lateral: float = clampf(velocity.dot(hand_node.global_transform.basis.x) / 10.0, -1.0, 1.0)
	var forward: float = clampf(velocity.dot(-hand_node.global_transform.basis.z) / 10.0, -1.0, 1.0)
	var bob: float = 0.0
	
	if actor_bobber.is_bobbing():
		bob = sin(actor_bobber.get_bob_time()) * bob_amount
	
	target = Vector3(lateral * sway_amplitude, bob, -forward * sway_amplitude * 0.5)
	
	sway_offset = sway_offset.lerp(target, min(delta * 10.0, 1.0))
	return hand_node.global_transform.basis * sway_offset

func _get_sway_rotation(delta: float) -> Vector3:
	var target: Vector3 = Vector3.ZERO
	var yaw: float = hand_node.global_rotation_degrees.y
	var yaw_delta: float = wrapf(yaw - last_yaw, -180.0, 180.0)
	last_yaw = yaw
	look_velocity = lerpf(look_velocity, yaw_delta / max(delta, 0.001), 0.2)
	target.z = clampf(look_velocity / 300.0, -1.0, 1.0) * sway_rotation_amount
	var forward: float = clampf(body.velocity.dot(-hand_node.global_transform.basis.z) / 10.0, -1.0, 1.0)
	target.x = forward * sway_rotation_amount * 0.3
	sway_rotation = sway_rotation.lerp(target, min(delta * 8.0, 1.0))
	return sway_rotation
