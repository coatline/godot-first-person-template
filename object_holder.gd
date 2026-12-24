extends Node3D
class_name ObjectHolder

signal started_throw()
signal ended_throw()

signal attack_animation_finished()

@export var stamina_component: StaminaComponent

@export var animation_player: AnimationPlayer
@export var hand: Node3D

@export var source_actor: Node
@export var character_body_3d: CharacterBody3D

@export var drop_sound: Sound
@export var pick_up_sound: Sound

@export var max_throw_force: float = 20
@export var max_throw_time: float = 1

@export var punchable_hand: PunchableHand
@export var unarmed_attack_range: float = 0.7

var holdable_object: HoldableObject = null

var throw_time: float
var throwing: bool

func pickup(obj: HoldableObject):
	if holdable_object != null:
		try_drop(_get_throw_force())
	
	holdable_object = obj
	holdable_object.pickup(self)
	
	holdable_object.left_hand.connect(object_gone)
	holdable_object.destroyed.connect(object_gone)
	SoundManager.play_sound(pick_up_sound, global_position)

func object_gone():
	if holdable_object:
		holdable_object.left_hand.disconnect(object_gone)
		holdable_object.destroyed.disconnect(object_gone)
		holdable_object = null
		
		if throwing:
			ended_throw.emit()
			throwing = false

func start_throw():
	if holdable_object:
		throwing = true
		throw_time = Time.get_ticks_msec()
		started_throw.emit()

func end_throw():
	if throwing:
		try_drop(_get_throw_force())

func try_drop(force: float):
	if holdable_object:
		var obj = holdable_object
		character_body_3d.add_collision_exception_with(obj)
		holdable_object.drop(-global_transform.basis.z, force)
		SoundManager.play_sound(drop_sound, global_position)
		await get_tree().create_timer(.5).timeout
		if obj:
			character_body_3d.remove_collision_exception_with(obj)

func try_use(delta: float, started: bool = false, finished: bool = false) -> void:
	if holdable_object:
		holdable_object.try_use(-global_transform.basis.z, delta, started, finished)
	elif started and punchable_hand:
		if try_consume_stamina(0.25):
			punchable_hand.punch()

func knock_back(direction: Vector3, force: float) -> void:
	if source_actor and source_actor.has_method("knock_back"):
		source_actor.call("knock_back", direction, force)
	
func try_consume_stamina(amount: float) -> bool:
	if stamina_component.stamina >= amount:
		stamina_component.consume(amount)
		return true
	return false

func try_punch() -> void:
	if punchable_hand:
		punchable_hand.punch()

func _physics_process(_delta: float) -> void:
	if holdable_object:
		var rot_x = 0
		if holdable_object.rotate_vertically:
			rot_x = hand.global_rotation_degrees.x
		var rot = Vector3(rot_x, hand.global_rotation_degrees.y, hand.global_rotation_degrees.z)
		holdable_object.hold(hand.global_transform.origin, rot)

func _get_throw_force() -> float:
	var throw_strength_percentage: float = clampf(((Time.get_ticks_msec() - throw_time) / 1000.0) / max_throw_time, 0, 1)
	return max_throw_force * pow(throw_strength_percentage, 2)

func finish_attack_animation() -> void:
	attack_animation_finished.emit()

func has_item() -> bool: return holdable_object != null

func get_attack_range() -> float:
	if holdable_object:
		return holdable_object.attack_range
	return unarmed_attack_range
