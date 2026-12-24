extends Node3D
class_name Attacker

signal attacked(target: Node3D)

@export var strike_cast: StrikeCast
@export var knockback: float = 25.0
@export var damage: float = 25.0

func _ready() -> void:
	strike_cast.target_struck.connect(_target_struck)

func _target_struck(_target: Node3D, _point: Vector3, _normal: Vector3, _source_actor: Node):
	if _target == _source_actor:
		return
	
	if _target.is_in_group("attackable"):
		var player_team: bool = _target.is_in_group("player_team")
		
		if _source_actor == null:
			print(get_parent().name + "'s strikecast source_actor is null")
		elif player_team == _source_actor.is_in_group("player_team"):
			return
		
		#if _target.has_method("receive_attack"):
		var direction: Vector3 = (_target.global_position - global_position).normalized()
		var info: AttackInfo = AttackInfo.new(damage, direction, knockback, _source_actor)
		#_target.receive_attack(info)
		
		Health.find(_target).receive_attack(info)
			#attacked.emit(_target)
	elif _target is RigidBody3D:
		var direction: Vector3 = (_target.global_position - global_position).normalized()
		_target.apply_impulse(direction * knockback * 0.5)
