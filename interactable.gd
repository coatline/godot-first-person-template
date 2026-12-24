extends Node3D
class_name Interactable

# NOTE: remember to set the collision layer to "interactable"

var cannot_interact: bool

# Override this function with your interact functionality
func interact(interactor: Interactor):
	pass

func interact_text(interactor: Interactor) -> String: return "Interact"
func can_interact(interactor: Interactor) -> bool: return cannot_interact == false
