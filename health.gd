extends Node
class_name Health

signal health_changed(new_amount: float)
signal attacked(attack: AttackInfo)
signal healed(amount: float)
signal destroying()
signal respawned()
signal died()

@export var body: PhysicsBody3D
@export var destroy_root_on_death: bool = true
@export var sound_on_death: Sound
@export var sound_on_hurt: Sound
@export var root_node: Node

@export var max_health: float = 100.0
@onready var current_health = max_health:
	set(value):
		current_health = clamp(value, 0, max_health)
		health_changed.emit(current_health)
	get:
		return current_health

var invincible = false
var dead: bool = false

func kill():
	if dead:
		return
	
	dead = true
	current_health = 0
	SoundManager.play_sound(sound_on_death, root_node.global_position)
	died.emit()
	
	if destroy_root_on_death:
		destroy()

func receive_attack(attack_info: AttackInfo):
	if dead:
		return
	
	if body is CharacterBody3D:
		body.velocity += attack_info.knockback * attack_info.direction
	elif body is RigidBody3D:
		body.linear_velocity += attack_info.knockback * attack_info.direction
	
	if dead or attack_info.damage == 0 or invincible:
		return
	
	current_health -= attack_info.damage
	SoundManager.play_sound(sound_on_hurt, root_node.global_position)
	attacked.emit(attack_info)
	
	if current_health <= 0:
		kill()

func heal(amount: float):
	current_health += amount
	healed.emit(amount)

func respawn() -> void:
	current_health = max_health
	dead = false
	respawned.emit()

func destroy():
	destroying.emit()
	root_node.queue_free()

func get_health_percentage() -> float:
	return current_health / max_health

static var _by_body_id: Dictionary[int, Health] = {}

var _body_id: int

func _ready() -> void:
	_body_id = get_parent().get_instance_id()
	_by_body_id[_body_id] = self

func _exit_tree() -> void:
	_by_body_id.erase(_body_id)

static func find(target: Node) -> Health:
	if target is Health:
		return target

	var health: Health = _by_body_id.get(target.get_instance_id())
	if is_instance_valid(health):
		return health

	# Fallback for Health nodes that aren't registered under this exact target.
	return Utils.find_node_of_type(target, &"Health") as Health
