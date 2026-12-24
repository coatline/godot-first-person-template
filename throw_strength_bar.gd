extends TextureProgressBar
class_name ThrowStrengthBar

@export var object_holder: ObjectHolder

var elapsed: float

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	object_holder.started_throw.connect(_started_throw)
	object_holder.ended_throw.connect(_ended_throw)

func _started_throw() -> void:
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	elapsed = 0

func _ended_throw() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED

func _process(delta: float) -> void:
	elapsed += delta
	
	value = elapsed / object_holder.max_throw_time
