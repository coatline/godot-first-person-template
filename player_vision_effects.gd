extends Control
class_name PlayerVisionEffects

@export var eyes_texture: TextureRect
@export var blood_texture: TextureRect
@export var health: Health

func _ready() -> void:
	health.died.connect(_died)
	health.respawned.connect(_respawned)
	health.attacked.connect(_damaged)
	eyes_texture.self_modulate.a = 0
	blood_texture.self_modulate.a = 0
	visible = true

func _damaged(_attack_info: AttackInfo) -> void:
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(blood_texture, "self_modulate:a", 0.5 - health.get_health_percentage() / 2, 0.05)

func _died() -> void:
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(eyes_texture, "self_modulate", Color.WHITE, 0.05)
	await fade_tween.finished
	fade_tween = create_tween()
	fade_tween.tween_property(eyes_texture, "self_modulate", Color.BLACK - Color(0, 0, 0, 0.5), 0.05)

func _respawned() -> void:
	blood_texture.self_modulate.a = 0
	var fade_tween: Tween = create_tween()
	fade_tween.tween_property(eyes_texture, "self_modulate:a", 0, 0.2)
