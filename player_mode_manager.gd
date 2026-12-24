extends Node
class_name PlayerModeManager

enum Mode { DEFAULT, DEAD, COMPUTER }

@export var health: Health
@export var player_controller: PlayerController

var mode: Mode = Mode.DEFAULT
var current_mask: int = _get_controls_mask(Mode.DEFAULT)

func _ready() -> void:
	health.died.connect(func(): set_mode(Mode.DEAD))

func _get_controls_mask(_mode: Mode) -> int:
	match _mode:
		Mode.DEFAULT:  return ActorControls.ALL
		Mode.COMPUTER: return ActorControls.NONE
		Mode.DEAD:     return ActorControls.NONE
		_:             return ActorControls.ALL

func set_mode(new_mode: Mode) -> void:
	if new_mode == mode:
		return

	mode = new_mode
	current_mask = _get_controls_mask(new_mode)

	if (current_mask & ActorControls.MOVE) == 0:
		player_controller.movement_state_machine.set_inputs(Vector2.ZERO)

	(player_controller.interactor as PlayerInteractor).set_interaction_available((current_mask & ActorControls.INTERACT) != 0)
