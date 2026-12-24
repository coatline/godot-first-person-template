extends NodeStateMachine
class_name MovementStateMachine

signal jumped
signal landed

@export var sprint_state: SprintMovementState
@export var walk_state: WalkMovementState
@export var crouch_state: CrouchMovementState
@export var slide_state: SlideMovementState

@export var slide_start_speed: float = 2.0

@export var head: Node3D

@export var body: CharacterBody3D

@export var ground_raycast: RayCast3D

@export var jump_velocity = 8.0
@export var gravity: float = 19.6

@export var collision_shape: CollisionShape3D

var standing_height: float
var crouch_transition_speed: float = 8.0

var is_trying_to_crouch: bool
var is_trying_to_sprint: bool

var target_height: float
var current_gravity: float
var move_input: Vector2

var was_on_floor_last_frame: bool
var is_on_floor: bool

func _ready() -> void:
	current_gravity = gravity
	standing_height = collision_shape.shape.height
	was_on_floor_last_frame = body.is_on_floor()
	try_set_state(walk_state)

func do_crouch(delta: float):
	var transition_speed: float = crouch_transition_speed * delta 
	collision_shape.shape.height = lerp(collision_shape.shape.height, target_height, transition_speed)
	collision_shape.position.y = lerp(collision_shape.position.y, target_height * 0.5, transition_speed)
	if head:
		head.position.y = lerp(head.position.y, target_height, crouch_transition_speed * delta)

func switch_to_crouch_state() -> void:
	if is_on_floor:
		if get_horizontal_velocity().length() > slide_start_speed:
			try_set_state(slide_state)
		else:
			try_set_state(crouch_state)

func switch_to_walking_state() -> void:
	if is_trying_to_sprint:
		try_set_state(sprint_state)
	else:
		try_set_state(walk_state)

func try_jump() -> void:
	if ground_raycast.is_colliding():
		body.velocity.y = jump_velocity
		jumped.emit()

func _physics_process(delta: float) -> void:
	super(delta)
	
	body.velocity.y -= current_gravity * delta
	do_crouch(delta)
	
	body.move_and_slide()
	is_on_floor = body.is_on_floor()
	
	var last_frame = was_on_floor_last_frame
	was_on_floor_last_frame = is_on_floor
	if last_frame == false && was_on_floor_last_frame == true:
		landed.emit()

func get_horizontal_velocity() -> Vector3:
	return Vector3(body.velocity.x, 0.0, body.velocity.z)

func set_inputs(input: Vector2) -> void:
	move_input = input

func move_by_current_input(speed: float, acceleration: float, delta: float, penalize_airspeed: bool = true) -> void:
	if penalize_airspeed:
		if is_on_floor == false:
			acceleration *= 0.15
	
	var head_forward = head.global_transform.basis.z
	var move_dir = Vector3(head_forward.x, 0, head_forward.z).normalized()
	var final_dir = (move_dir * move_input.y + head.global_transform.basis.x * move_input.x).normalized()
	body.velocity.x = lerp(body.velocity.x, final_dir.x * speed, acceleration * delta)
	body.velocity.z = lerp(body.velocity.z, final_dir.z * speed, acceleration * delta)
