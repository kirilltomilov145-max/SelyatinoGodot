class_name SelyatinoInteractable
extends Node3D

@export var interaction_prompt: String = "[E] Осмотреть"
@export var notification_message: String = ""
@export var grant_key_item_id: String = ""
@export var grant_key_item_name: String = ""
@export var b_advance_quest_stage: bool = false
@export var target_quest_stage: int = 4 # QuestManager.QuestStage.COMPLETED
@export var required_stage: int = -1
@export var stage_locked_message: String = ""
@export var b_one_time_interaction: bool = false
@export var b_destroy_on_interact: bool = false

var b_has_interacted: bool = false


func get_interaction_prompt() -> String:
	if b_one_time_interaction and b_has_interacted:
		return ""
	return interaction_prompt


func on_interact(interactor: Node) -> void:
	if b_one_time_interaction and b_has_interacted:
		return

	if required_stage >= 0 and not QuestManager.is_stage_at_least(required_stage):
		if not stage_locked_message.is_empty():
			QuestManager.show_hud_message(stage_locked_message, 4.5)
		return

	b_has_interacted = true

	if not grant_key_item_id.is_empty():
		var inv: InventoryComponent = interactor.find_child("InventoryComponent", true, false) if interactor else null
		if inv:
			inv.add_item(grant_key_item_id, grant_key_item_name if not grant_key_item_name.is_empty() else grant_key_item_id)
		else:
			QuestManager.add_key_item(grant_key_item_id)

	if b_advance_quest_stage and not QuestManager.is_stage_at_least(target_quest_stage):
		QuestManager.set_quest_stage(target_quest_stage)

	if not notification_message.is_empty():
		QuestManager.show_hud_message(notification_message, 5.5)

	if b_destroy_on_interact:
		queue_free()
