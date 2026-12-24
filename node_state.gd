extends Node
class_name NodeState

func enter() -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func exit():
	pass

func name():
	return get_script().get_global_name() + " (unnamed)"
