extends Node

enum QuestStage {
	STATION = 0,
	COURTYARDS = 1,
	DK_MECHTA = 2,
	FOREST_PARK = 3,
	COMPLETED = 4,
}

signal objective_changed(new_objective: String)
signal quest_stage_changed(new_stage: int)
signal zone_changed(zone_name: String)
signal hud_message_requested(message: String, duration: float)
signal note_requested(title: String, body: String)
signal dialogue_requested(dialogue_comp: Node, speaker: String, body: String, choices: Array)
signal ui_closed()
signal inventory_toggled()
signal player_registered(player: Node)

var current_stage: int = QuestStage.STATION
var current_objective: String = ""
var current_zone_name: String = "Станция Селятино"
var collected_key_items: Dictionary = {}
var quest_flags: Dictionary = {}
var read_notes: Array[Dictionary] = []
var active_player: Node = null
var active_dialogue: Node = null
var is_note_open: bool = false
var is_inventory_open: bool = false


func _ready() -> void:
	_ensure_input_actions()
	current_stage = QuestStage.STATION
	current_objective = get_default_objective_for_stage(current_stage)


func _ensure_input_actions() -> void:
	var defs := {
		"move_forward": KEY_W,
		"move_backward": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D,
		"sprint": KEY_SHIFT,
		"jump": KEY_SPACE,
		"interact": KEY_E,
		"inventory": KEY_TAB,
		"close_ui": KEY_ESCAPE,
		"dialogue_choice_1": KEY_1,
		"dialogue_choice_2": KEY_2,
		"dialogue_choice_3": KEY_3,
		"toggle_headlights": KEY_F,
		"toggle_camera": KEY_C,
	}
	for action_name in defs:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
			var ev := InputEventKey.new()
			ev.physical_keycode = defs[action_name]
			InputMap.action_add_event(action_name, ev)



func register_player(player: Node) -> void:
	active_player = player
	player_registered.emit(player)


func set_objective(new_objective: String) -> void:
	current_objective = new_objective
	objective_changed.emit(current_objective)


func set_quest_stage(new_stage: int) -> void:
	if current_stage == new_stage:
		return
	current_stage = new_stage
	quest_stage_changed.emit(current_stage)
	set_objective(get_default_objective_for_stage(current_stage))


func advance_if_at_stage(expected_current_stage: int, next_stage: int) -> void:
	if current_stage == expected_current_stage:
		set_quest_stage(next_stage)


func is_stage_at_least(stage: int) -> bool:
	return current_stage >= stage


func get_quest_progress() -> float:
	const MAX_STAGES := 4.0
	return clampf(float(current_stage) / MAX_STAGES, 0.0, 1.0)


func set_quest_flag(flag_id: String, value: bool = true) -> void:
	if flag_id.is_empty():
		return
	if value:
		quest_flags[flag_id] = true
	else:
		quest_flags.erase(flag_id)


func has_quest_flag(flag_id: String) -> bool:
	return not flag_id.is_empty() and quest_flags.get(flag_id, false)


func add_key_item(item_id: String) -> void:
	if not item_id.is_empty():
		collected_key_items[item_id] = true


func has_key_item(item_id: String) -> bool:
	return not item_id.is_empty() and collected_key_items.get(item_id, false)


func set_zone_name(zone_name: String) -> void:
	if zone_name.is_empty():
		return
	current_zone_name = zone_name
	zone_changed.emit(current_zone_name)


func show_hud_message(message: String, duration: float = 4.0) -> void:
	if not message.is_empty():
		hud_message_requested.emit(message, duration)


func show_note(title: String, body: String) -> void:
	is_note_open = true
	var already_saved := false
	for note_entry in read_notes:
		if note_entry.get("title", "") == title:
			already_saved = true
			break
	if not already_saved:
		read_notes.append({"title": title, "body": body})
	note_requested.emit(title, body)


func show_dialogue(dialogue_comp: Node, speaker: String, body: String, choices: Array) -> void:
	active_dialogue = dialogue_comp
	dialogue_requested.emit(dialogue_comp, speaker, body, choices)


func select_dialogue_choice(choice_index: int) -> void:
	if active_dialogue and is_instance_valid(active_dialogue) and active_dialogue.has_method("select_choice"):
		active_dialogue.select_choice(choice_index, active_player)


func close_dialogue_or_note() -> void:
	var was_open := (active_dialogue != null) or is_note_open
	active_dialogue = null
	is_note_open = false
	if was_open:
		ui_closed.emit()


func toggle_inventory() -> void:
	is_inventory_open = not is_inventory_open
	inventory_toggled.emit()


func is_dialogue_open() -> bool:
	return active_dialogue != null and is_instance_valid(active_dialogue)


static func get_default_objective_for_stage(stage: int) -> String:
	match stage:
		QuestStage.STATION:
			return "Выйти со станции Селятино и перейти пути"
		QuestStage.COURTYARDS:
			return "Найти пропуск во дворах у панельных домов"
		QuestStage.DK_MECHTA:
			return "Добраться до ДК «Мечта» и поговорить со сторожем"
		QuestStage.FOREST_PARK:
			return "Пройти через лесопарк к остановке на Киевском шоссе"
		QuestStage.COMPLETED:
			return "История «Селятино» завершена"
		_:
			return ""
