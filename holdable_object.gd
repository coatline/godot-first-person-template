extends Interactable
class_name HoldableObject

signal picked_up
signal left_hand
signal destroyed

@export var registered_object: RegisteredObject
@export var display_name_override: String
@export var attack_range: float = 0.7
@export var stamina_on_use: float = 0.25
@export var collider: CollisionShape3D
@export var hold_position: Marker3D
@export var rb: RigidBody3D

var object_holder: ObjectHolder
var hold_position_offset: Vector3
var hold_rotation_offset: Vector3

func pickup(_object_holder: ObjectHolder):
	object_holder = _object_holder
	rb.freeze = true
	collider.disabled = true
	rb.linear_velocity = Vector3.ZERO
	rb.angular_velocity = Vector3.ZERO

	rb.contact_monitor = false
	rb.gravity_scale = 0.0

	picked_up.emit()

func drop(direction: Vector3, force: float, _angular_force: float = 0.0) -> void:
	leave_hand()
	var throw_dir := direction.normalized()
	rb.apply_impulse(throw_dir * force)

	var pitch_axis := throw_dir.cross(Vector3.UP).normalized()
	
	if pitch_axis.is_zero_approx():
		pitch_axis = Vector3.RIGHT
	
	rb.angular_velocity = pitch_axis * _angular_force

func leave_hand():
	rb.freeze = false
	collider.disabled = false
	rb.contact_monitor = true
	rb.gravity_scale = 1.0
	object_holder = null
	
	left_hand.emit()

func hold(pos: Vector3, rot_degrees: Vector3) -> void:
	rb.linear_velocity = Vector3.ZERO
	rb.angular_velocity = Vector3.ZERO
	
	pos += hold_position_offset
	rot_degrees += hold_rotation_offset
	
	# 1. Convert incoming target hand Euler angles to a Basis matrix
	var hand_basis := Basis.from_euler(Vector3(
		deg_to_rad(rot_degrees.x),
		deg_to_rad(rot_degrees.y),
		deg_to_rad(rot_degrees.z)
	))

	# 2. Subtract the hold_position's local rotation offset
	if hold_position:
		var marker_local_basis: Basis = hold_position.transform.basis
		# Apply inverse marker rotation to offset the grip orientation
		global_transform.basis = hand_basis * marker_local_basis.inverse()
		
		# 3. Apply positional offset relative to the newly calculated orientation
		var global_offset: Vector3 = global_transform.basis * hold_position.position
		global_position = pos - global_offset
	else:
		global_transform.basis = hand_basis
		global_position = pos

func interact(interactor: Interactor) -> void:
	super(interactor)
	interactor.object_holder.pickup(self)

# Override this for custom try_use functionality
func try_use(_direction: Vector3, _delta: float, _started: bool = false, _finished: bool = false) -> void:
	if _started and object_holder.try_consume_stamina(stamina_on_use):
		object_holder.try_punch()

func can_interact(interactor: Interactor) -> bool:
	#return not interactor.object_holder.has_item() and cannot_interact == false
	return cannot_interact == false

func _exit_tree():
	destroyed.emit()

func get_source_actor() -> Node:
	if object_holder:
		return object_holder.source_actor
	return null

func is_held() -> bool:
	return object_holder != null

func rotate_vertically() -> bool: return true
func text_color() -> Color: return Color.DARK_SALMON
func use_text() -> String: return Utils.get_verb_item_string("Use ", self)
func interact_text(interactor: Interactor) -> String: return Utils.get_verb_item_string("Pickup ", self)

func get_save_data() -> Dictionary:
	var registered_object_save_data = registered_object.get_save_data()
	registered_object_save_data["global_position"] = [global_position.x, global_position.y, global_position.z]
	registered_object_save_data["linear_velocity"] = [rb.linear_velocity.x, rb.linear_velocity.y, rb.linear_velocity.z]
	return registered_object_save_data

func load_save_data(save_data: Dictionary):
	registered_object.load_save_data(save_data)
	
	var pos_arr = save_data["global_position"]
	global_position = Vector3(pos_arr[0], pos_arr[1], pos_arr[2])
	var vel_arr = save_data["linear_velocity"]
	rb.linear_velocity = Vector3(vel_arr[0], vel_arr[1], vel_arr[2])
