class_name SelyatinoElektrichka
extends Node3D

enum ElektrichkaState {
	APPROACHING,
	STOPPED_AT_PLATFORM,
	DEPARTING,
	WAITING_OFFSCREEN,
}

@export var route_name: String = "Электричка Москва (Киевский вокзал) — Нара"
@export var track_direction: Vector3 = Vector3(1.0, 0.0, 0.0)
@export var max_speed: float = 18.0
@export var initial_offset: float = -55.0
@export var approach_distance: float = 120.0
@export var depart_distance: float = 130.0
@export var platform_dwell_time: float = 15.0
@export var offscreen_wait_time: float = 8.0

var state: int = ElektrichkaState.APPROACHING
var current_speed: float = 0.0
var current_progress: float = 0.0
var state_timer: float = 0.0
var platform_position: Vector3 = Vector3.ZERO


func _ready() -> void:
	platform_position = global_position
	track_direction = track_direction.normalized()
	current_progress = initial_offset
	current_speed = max_speed * 0.7
	global_position = platform_position + track_direction * current_progress
	state = ElektrichkaState.APPROACHING


func _process(delta: float) -> void:
	match state:
		ElektrichkaState.APPROACHING:
			var dist_to_stop: float = maxf(0.0, -current_progress)
			var target_speed: float = clampf(dist_to_stop * 0.5, 4.0, max_speed)
			current_speed = move_toward(current_speed, target_speed, delta * 8.0)
			current_progress += current_speed * delta

			if current_progress >= 0.0:
				current_progress = 0.0
				current_speed = 0.0
				state = ElektrichkaState.STOPPED_AT_PLATFORM
				state_timer = platform_dwell_time

			global_position = platform_position + track_direction * current_progress

		ElektrichkaState.STOPPED_AT_PLATFORM:
			state_timer -= delta
			if state_timer <= 0.0:
				state = ElektrichkaState.DEPARTING

		ElektrichkaState.DEPARTING:
			current_speed = move_toward(current_speed, max_speed, delta * 4.0)
			current_progress += current_speed * delta
			global_position = platform_position + track_direction * current_progress

			if current_progress >= depart_distance:
				state = ElektrichkaState.WAITING_OFFSCREEN
				state_timer = offscreen_wait_time
				visible = false

		ElektrichkaState.WAITING_OFFSCREEN:
			state_timer -= delta
			if state_timer <= 0.0:
				current_progress = -approach_distance
				current_speed = max_speed * 0.7
				global_position = platform_position + track_direction * current_progress
				visible = true
				state = ElektrichkaState.APPROACHING


func get_interaction_prompt() -> String:
	return "[E] Осмотреть электричку"


func on_interact(_interactor: Node) -> void:
	var msg := ""
	if state == ElektrichkaState.STOPPED_AT_PLATFORM:
		msg = "%s — посадка открыта. Но тебе ещё рано уезжать из Селятино." % route_name
	else:
		msg = "%s — состав в движении." % route_name
	QuestManager.show_hud_message(msg, 4.0)
