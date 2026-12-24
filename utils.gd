class_name Utils
extends RefCounted

static func get_item_string(holdable_object: HoldableObject) -> String:
	var name: String = holdable_object.display_name_override
	if name == "":
		name = holdable_object.registered_object.type.name
	return "[color=%s]%s[/color]" % [holdable_object.text_color().to_html(), name]

static func color_string(message: String, color: Color) -> String:
	return "[color=%s]%s[/color]" % [color.to_html(), message]

static func get_verb_item_string(message: String, holdable_object: HoldableObject) -> String:
	var name: String = holdable_object.display_name_override
	if name == "":
		name = holdable_object.registered_object.type.name
	return "%s[color=%s]%s[/color]" % [message, holdable_object.text_color().to_html(), (name)]

static func apply_texture_to_face(face_mesh: MeshInstance3D, tex: Texture2D) -> void:
	var mat: StandardMaterial3D = get_new_material()
	mat.albedo_texture = tex
	face_mesh.set_surface_override_material(0, mat)

static func get_new_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.uv1_scale = Vector3.ONE
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat

static func get_closest_object_xz(nodes: Array[Variant], requester_pos: Vector3) -> Variant:
	var closest_obj: Variant = null
	var min_dist_squared: float = INF

	for node: Variant in nodes:
		if not is_instance_valid(node):
			continue

		var dx: float = requester_pos.x - node.global_position.x
		var dz: float = requester_pos.z - node.global_position.z
		var dist_squared: float = dx * dx + dz * dz

		if dist_squared < min_dist_squared:
			min_dist_squared = dist_squared
			closest_obj = node

	return closest_obj

# Finds the first node of the given type under target (including target itself).
# type can be a Script or a class name String/StringName, e.g. &"Health".
# Set recursive to true to search the whole subtree instead of direct children.
static func find_node_of_type(target: Node, type: Variant, recursive: bool = false) -> Node:
	if target == null:
		return null

	if _node_is_type(target, type):
		return target

	for child in target.get_children():
		if _node_is_type(child, type):
			return child

		if recursive:
			var found: Node = find_node_of_type(child, type, true)
			if found != null:
				return found

	return null

static func _node_is_type(node: Node, type: Variant) -> bool:
	if node == null:
		return false

	var script: Script = node.get_script()

	if type is Script:
		while script != null:
			if script == type:
				return true
			script = script.get_base_script()
		return false

	if type is String or type is StringName:
		var type_name := StringName(type)

		if node.is_class(str(type_name)):
			return true

		while script != null:
			if script.get_global_name() == type_name:
				return true
			script = script.get_base_script()
		return false

	return false

static func calculate_decay_cost(base_cost: float, age: float, max_age_in_seconds: float, curve: float = 2.0) -> float:
	var life_ratio: float = clampf(1.0 - (age / max_age_in_seconds), 0.0, 1.0)
	return pow(life_ratio, curve) * base_cost

static func predict_need_change(current_val: float, hours: float, hours_to_empty: float, increase: bool = false) -> float:
	var change = hours / hours_to_empty
	if increase:
		return clampf(current_val + change, 0.0, 1.0)
	else:
		return clampf(current_val - change, 0.0, 1.0)

static func format_minutes(total_minutes: int) -> String:
	if total_minutes <= 0:
		return "0m"
	
	var d: = total_minutes / 1440
	var h = (total_minutes % 1440) / 60
	var m = total_minutes % 60
	
	var result = ""
	
	if d > 0:
		result += str(d) + "d "
	if h > 0:
		result += str(h) + "h "
	if m > 0 or result == "":
		result += str(m) + "m"
		
	return result.strip_edges()
