extends Resource
class_name Sound

@export var audio_clips: Array[AudioStream] = []
@export var max_carry_distance: float = 45
@export var pitch_variation: Vector2 = Vector2(-.2, .2)
@export var pitch_shift: float = 1.0
@export var name: String

func get_random_sound():
	return audio_clips[randi_range(0, len(audio_clips) - 1)]
