class_name SelyatinoDoor
extends Node3D

@export var required_key_item_id: String = "Key_SelyatinoPass"
@export var locked_message: String = "Дверь заперта. Нужен пропуск."
@export var unlocked_message: String = ""
@export var open_angle: float = -95.0
@export var open_speed: float = 3.5
@export var b_advance_quest_stage_on_open: bool = false
@export var target_quest_stage: int = 2 # QuestManager.QuestStage.DK_MECHTA

var b_is_open: bool = false
var b_quest_advanced: bool = false
var _closed_rotation_y: float = 0.0

@onready var hinge_root: Node3D = self


func _ready() -> void:
	_closed_rotation_y = rotation.y


func _process(delta: float) -> void:
	var target_y := _closed_rotation_y + deg_to_rad(open_angle) if b_is_open else _closed_rotation_y
	rotation.y = lerp_angle(rotation.y, target_y, clampf(delta * open_speed, 0.0, 1.0))


func get_interaction_prompt() -> String:
	return "[E] Закрыть дверь" if b_is_open else "[E] Открыть дверь"


func on_interact(interactor: Node) -> void:
	if not b_is_open and not required_key_item_id.is_empty():
		var has_key := QuestManager.has_key_item(required_key_item_id)
		if not has_key and interactor and is_instance_valid(interactor):
			var inv: InventoryComponent = interactor.find_child("InventoryComponent", true, false)
			if inv:
				has_key = inv.has_item(required_key_item_id)

		if not has_key:
			QuestManager.show_hud_message(locked_message, 3.5)
			return

	b_is_open = not b_is_open

	if b_is_open and not unlocked_message.is_empty():
		QuestManager.show_hud_message(unlocked_message, 3.5)

	if b_is_open and b_advance_quest_stage_on_open and not b_quest_advanced:
		b_quest_advanced = true
		if not QuestManager.is_stage_at_least(target_quest_stage):
			QuestManager.set_quest_stage(target_quest_stage)
