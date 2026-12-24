extends ShapeCast3D
class_name StrikeCast

signal target_struck(target: Node3D, point: Vector3, normal: Vector3, source_actor: Node)

var hit_colliders: Array[Node3D]
var source_actor: Node

func start_strike(_source_actor: Node) -> void:
	enabled = true
	source_actor = _source_actor

func end_strike():
	enabled = false
	hit_colliders.clear()
	source_actor = null

func _physics_process(_delta: float) -> void:
	if enabled == false:
		return
	
	force_shapecast_update()
	
	if not is_colliding():
		return
	
	if is_instance_valid(source_actor) == false:
		source_actor = null
	
	var collision_count: int = get_collision_count()
	
	for i in range(collision_count):
		var collider = get_collider(i)
		
		if not collider or hit_colliders.has(collider):
			continue
		
		hit_colliders.append(collider)
		
		var hit_data: Dictionary = {
			"collider": collider,
			"point": get_collision_point(i),
			"normal": get_collision_normal(i)
		}
		
		target_struck.emit(collider, hit_data.point, hit_data.normal, source_actor)
