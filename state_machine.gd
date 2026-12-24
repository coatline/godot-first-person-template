extends Node
class_name StateMachine

signal state_changed(new_state: State)

var current_state: State = null

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func try_set_state(new_state: State) -> void:
	#print("Trying to set %s state to %s" % [get_parent().name, new_state.name()])
	
	if current_state == new_state:
		return

	if current_state:
		current_state.exit()

	current_state = new_state
	
	if current_state:
		current_state.enter()
	
	state_changed.emit(current_state)
