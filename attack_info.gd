extends RefCounted
class_name AttackInfo

var damage: float
var knockback: float
var direction: Vector3
var source_actor: Node

func _init(_damage: float, _direction: Vector3 = Vector3.ZERO, _knockback: float = 0.0, _source_actor: Node = null) -> void:
	damage = _damage
	knockback = _knockback
	direction = _direction
	source_actor = _source_actor
