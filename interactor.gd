extends Node
class_name Interactor

# This reference is so that interactable objects can access the player's properties 
@export var object_holder: ObjectHolder
@export var head: Node3D
@export var actor: Node

func try_interact_with(new_interactable: Interactable) -> bool:
	if new_interactable.can_interact(self) == false:
		return false
	
	new_interactable.interact(self)
	return true
