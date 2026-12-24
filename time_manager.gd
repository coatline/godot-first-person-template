extends Node
class_name TimeManager

class TimedCallback extends RefCounted:
	var target_hour: float
	var function: Callable
	var triggered_today: bool = false
	var oneshot: bool = false

	func _init(_target_hour: float, _function: Callable, _skip_today: bool = false, _oneshot: bool = true) -> void:
		target_hour = _target_hour
		function = _function
		triggered_today = _skip_today
		oneshot = _oneshot


static var I: TimeManager

const SECONDS_PER_MINUTE = 60
const MINUTES_PER_HOUR = 60
const HOURS_PER_DAY = 24
const MINUTES_PER_DAY = HOURS_PER_DAY * MINUTES_PER_HOUR
const SECONDS_PER_HOUR = MINUTES_PER_HOUR * SECONDS_PER_MINUTE
const SECONDS_PER_DAY = HOURS_PER_DAY * SECONDS_PER_HOUR

@export var real_minutes_per_day: float = 20.0
@export var start_day: int = 0
@export_range(0, 23) var start_hour: int = 8
@export_range(0, 59) var start_minute: int = 0

signal time_scale_changed(new_scale: float)
signal minute_passed(last_minute: int)
signal new_day(day: int)

var time_scale: float = 1.0

# Total seconds passed since Day 0, 00:00:00
var total_seconds: float = 0.0
var total_minutes: float = 0.0
var real_seconds_to_game_seconds: float
var real_seconds_to_game_minutes: float
var real_seconds_to_game_hours: float

var last_whole_minute: int = 0
var last_day: int = 0

var timed_callbacks: Array[TimedCallback] = []

func _enter_tree() -> void:
	I = self
	
	real_seconds_to_game_seconds = SECONDS_PER_DAY / (real_minutes_per_day * SECONDS_PER_MINUTE)
	real_seconds_to_game_minutes = real_seconds_to_game_seconds / SECONDS_PER_MINUTE
	real_seconds_to_game_hours = real_seconds_to_game_minutes / MINUTES_PER_HOUR
	load_default_time()

func load_default_time() -> void:
	set_time(start_day, start_hour, start_minute)

func _process(delta: float) -> void:
	var prev_total_seconds: float = total_seconds
	
	var scaled_delta: float = delta * time_scale
	total_seconds += scaled_delta * real_seconds_to_game_seconds
	total_minutes += scaled_delta * real_seconds_to_game_minutes

	_update_timed_callbacks(prev_total_seconds, total_seconds)

	var new_minute: int = floori(total_minutes)
	if new_minute > last_whole_minute:
		last_whole_minute = new_minute
		minute_passed.emit(last_whole_minute)

func _update_timed_callbacks(prev_total_sec: float, current_total_sec: float) -> void:
	var prev_hour: float = fmod(prev_total_sec, SECONDS_PER_DAY) / SECONDS_PER_HOUR
	var current_hour: float = fmod(current_total_sec, SECONDS_PER_DAY) / SECONDS_PER_HOUR
	var current_day_val: int = get_day()

	# Day rollover check
	if current_day_val > last_day:
		last_day = current_day_val
		for cb in timed_callbacks:
			cb.triggered_today = false
		new_day.emit(last_day)

	# Evaluate callbacks from back to front to allow safe removal
	for i in range(timed_callbacks.size() - 1, -1, -1):
		var cb: TimedCallback = timed_callbacks[i]
		if not cb.triggered_today and prev_hour < cb.target_hour and current_hour >= cb.target_hour:
			if cb.function.is_valid():
				cb.function.call()
			cb.triggered_today = true

			if cb.oneshot:
				timed_callbacks.remove_at(i)

func schedule_function(timed_callback: TimedCallback) -> void:
	timed_callbacks.append(timed_callback)

func schedule_delayed_function(delay_hours: float, delay_minutes: float, function: Callable, oneshot: bool = true) -> TimedCallback:
	var target_hour: float = get_future_target_hour(delay_hours, delay_minutes)
	var cb = TimedCallback.new(target_hour, function, false, oneshot)
	schedule_function(cb)
	return cb

func remove_scheduled_function(timed_callback: TimedCallback) -> void:
	timed_callbacks.erase(timed_callback)

func get_save_data() -> Dictionary:
	return {"type_id": "time", "total_seconds": total_seconds}

func load_save_data(save_data: Dictionary) -> void:
	total_seconds = save_data["total_seconds"]
	total_minutes = total_seconds / SECONDS_PER_MINUTE
	last_whole_minute = floori(total_minutes)
	last_day = get_day()

func set_time(target_day: int, target_hour: int, target_minute: int) -> void:
	total_seconds = (target_day * SECONDS_PER_DAY) + \
					(target_hour * SECONDS_PER_HOUR) + \
					(target_minute * SECONDS_PER_MINUTE)
	total_minutes = total_seconds / SECONDS_PER_MINUTE
	last_whole_minute = floori(total_minutes)
	last_day = target_day

func set_time_scale(new_scale: float) -> void:
	time_scale = max(0.0, new_scale)
	time_scale_changed.emit(time_scale)

func get_game_seconds_per_second() -> float:
	return real_seconds_to_game_seconds * time_scale

func get_game_minutes_per_second() -> float:
	return real_seconds_to_game_minutes * time_scale

func get_game_hours_per_second() -> float:
	return real_seconds_to_game_hours * time_scale

func get_day() -> float:
	return total_seconds / SECONDS_PER_DAY

func get_hour() -> float:
	return fmod(total_seconds, SECONDS_PER_DAY) / SECONDS_PER_HOUR

func get_minute() -> float:
	return fmod(total_seconds, SECONDS_PER_HOUR) / SECONDS_PER_MINUTE

func get_day_completion_percentage() -> float:
	return fmod(total_seconds, SECONDS_PER_DAY) / SECONDS_PER_DAY

func get_total_days_passed() -> float:
	return get_day() - start_day - (start_hour / float(HOURS_PER_DAY))

func get_future_target_hour(additional_hours: float = 0.0, additional_minutes: float = 0.0) -> float:
	var current_day_seconds: float = fmod(total_seconds, SECONDS_PER_DAY)
	var additional_seconds: float = (additional_hours * SECONDS_PER_HOUR) + (additional_minutes * SECONDS_PER_MINUTE)
	
	var future_day_seconds: float = fmod(current_day_seconds + additional_seconds, SECONDS_PER_DAY)
	return future_day_seconds / SECONDS_PER_HOUR

func get_time_string() -> String:
	var h: int = get_hour()
	var m: int = get_minute()
	var am_pm: String = "AM" if h < 12 else "PM"
	var display_hour: int = h % 12
	if display_hour == 0: display_hour = 12
	
	return "Day %d - %d:%02d %s" % [get_day(), display_hour, m, am_pm]
