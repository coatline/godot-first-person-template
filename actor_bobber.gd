extends Node
class_name ActorBobber

@export var movement_state_machine: MovementStateMachine
@export var speed_at_max_bob: float = 10.0

@export var frequency: float = 13.0
@export var min_speed: float = 0.5
@export var smooth_speed: float = 8.0

var bob_time: float = 0.0
var bobbing: bool = false

func get_bob_time() -> float:
	return bob_time

func is_bobbing() -> bool:
	return bobbing

func _physics_process(delta: float) -> void:
	var speed: float = movement_state_machine.get_horizontal_velocity().length()
	var moving: bool = movement_state_machine.is_on_floor and speed > min_speed and movement_state_machine.current_state is not SlideMovementState
	bobbing = moving
	
	var intensity: float = 0.0
	if moving:
		intensity = clampf(speed / speed_at_max_bob, 0.0, 1.5)
		bob_time += delta * frequency * intensity
