extends Node
class_name Game

@export var player: Player
@export var respawn_delay: float = 2.0

var spawn_position: Vector3

func _ready() -> void:
	if player:
		spawn_position = player.pos
		_bind_player(player)

	if GameSaveManager.I:
		GameSaveManager.I.game_loaded.connect(_on_game_loaded)

func _bind_player(new_player: Player) -> void:
	if new_player == null:
		return

	player = new_player
	if not new_player.health.died.is_connected(_on_player_died):
		new_player.health.died.connect(_on_player_died)

func _on_game_loaded() -> void:
	var loaded_player: Player = _get_current_player()
	if loaded_player:
		_bind_player(loaded_player)

func _get_current_player() -> Player:
	var registered: RegisteredObject = WorldRegistry.I.uuid_to_object.get("player")
	if registered and is_instance_valid(registered.root):
		return registered.root as Player

	if is_instance_valid(player) and not player.is_queued_for_deletion():
		return player

	return null

func _on_player_died() -> void:
	await get_tree().create_timer(respawn_delay).timeout

	if not is_inside_tree():
		return

	var current_player: Player = _get_current_player()
	if current_player and current_player.health.dead:
		current_player.respawn(spawn_position)
