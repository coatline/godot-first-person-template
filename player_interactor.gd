
extends Interactor
class_name PlayerInteractor

@export var interact_distance: float = 3.0
@export var keybinds_label: KeybindLabel
@export var raycast: RayCast3D

signal hover_changed(interactable: Interactable)

var hovered_object: Interactable = null
var interaction_available: bool = true

func _physics_process(_delta: float) -> void:
	if interaction_available == false:
		_clear_hover()
		return
	
	raycast.target_position = -raycast.transform.basis.z * interact_distance
	raycast.force_raycast_update()

	if not raycast.is_colliding():
		_clear_hover()
		return

	var collider: Object = raycast.get_collider()
	var interactable: Interactable = null

	while collider is Node:
		interactable = collider as Interactable
		if interactable == null and collider.is_in_group("interactable"):
			for child: Node in collider.get_children():
				if child is Interactable:
					interactable = child
					break
		if interactable != null:
			break
		collider = collider.get_parent()
	
	if interactable != null and interactable.can_interact(self):
		if hovered_object != interactable:
			hovered_object = interactable
			hover_changed.emit(hovered_object)
		
		keybinds_label.show_keybind(interactable.interact_text(self), "interact")
		return
	
	_clear_hover()

func try_interact() -> void:
	if interaction_available == false or hovered_object == null:
		return
	
	if not is_instance_valid(hovered_object) or not hovered_object.can_interact(self):
		_clear_hover()
		return
	
	keybinds_label.hide_keybind("interact")
	try_interact_with(hovered_object)

func set_interaction_available(available: bool) -> void:
	if interaction_available == available:
		return
	
	interaction_available = available

	if available == false:
		_clear_hover()

func _clear_hover() -> void:
	if hovered_object != null:
		hovered_object = null
		hover_changed.emit(null)
	keybinds_label.hide_keybind("interact")
