extends Node
class_name HeadBob

@export var head_offset_node: Node3D
@export var amplitude: float = 0.15
@export var sway_amplitude: float = 0.04
@export var smooth_speed: float = 8.0
@export var actor_bobber: ActorBobber

var starting_head_position: Vector3
var intensity_scale: float = 1.0

func _ready() -> void:
	starting_head_position = head_offset_node.position
	intensity_scale = SettingsSaveManager.head_bob_intensity / 100.0
	SettingsSaveManager.head_bob_intensity_changed.connect(func(value: float): intensity_scale = value / 100.0)

func _physics_process(delta: float) -> void:
	var target_position: Vector3 = starting_head_position
	if actor_bobber.is_bobbing():
		var bob: float = sin(actor_bobber.get_bob_time())
		var sway: float = cos(actor_bobber.get_bob_time() * 0.5)
		target_position += Vector3(sway * sway_amplitude, bob * amplitude, 0.0) * intensity_scale
	
	head_offset_node.position = head_offset_node.position.lerp(target_position, smooth_speed * delta)
