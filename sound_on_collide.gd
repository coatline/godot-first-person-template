extends Node
class_name SoundOnCollide

# NOTE: Please make sure that you enable "Contact Monitor" and set "Max Contacts Reported" to at least 1!

@export var sound: Sound
@export var rb: RigidBody3D
@export var max_impact_volume: float = 15.0

var max_dist_sqrd: float

func _ready() -> void:
	max_dist_sqrd = sound.max_carry_distance * sound.max_carry_distance
	rb.sleeping_state_changed.connect(_sleeping_state_changed)

func _sleeping_state_changed() -> void:
	if rb.sleeping == false:
		if not rb.body_entered.is_connected(_body_entered):
			rb.body_entered.connect(_body_entered)
	elif rb.body_entered.is_connected(_body_entered):
		rb.body_entered.disconnect(_body_entered)

func _body_entered(body: Node) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera and rb.global_position.distance_squared_to(camera.global_position) > max_dist_sqrd:
		return

	var impact: float = 0
	if body is RigidBody3D:
		impact = (rb.linear_velocity - body.linear_velocity).length()
	else:
		impact = rb.linear_velocity.length()
	
	if impact < 0.1:
		return
	
	SoundManager.play_sound(sound, rb.global_position, clampf(impact / max_impact_volume, 0.0, 1.0))
