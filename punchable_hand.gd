extends Sprite3D
class_name PunchableHand

@export var punch_strike_cast_3d: StrikeCast
@export var object_holder: ObjectHolder

func _ready() -> void:
	object_holder.attack_animation_finished.connect(punch_ended)
	punch_strike_cast_3d.source_actor = object_holder.source_actor

func punch() -> void:
	object_holder.animation_player.stop()
	object_holder.animation_player.play("punch")
	punch_strike_cast_3d.start_strike(object_holder.source_actor)

func punch_ended() -> void:
	punch_strike_cast_3d.end_strike()
