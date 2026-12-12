class_name DialogueComponent
extends Node

@export var speaker_name: String = "Житель Селятино"

# Array of dictionaries:
# {
#   "npc_text": String,
#   "choices": [
#     {
#       "choice_text": String,
#       "next_node_index": int, # -1 closes dialogue
#       "required_key_item_id": String,
#       "require_quest_stage": bool,
#       "required_stage": int,
#       "grant_item_id": String,
#       "grant_item_name": String,
#       "advance_quest_stage": bool,
#       "target_quest_stage": int,
#     }
#   ]
# }
var dialogue_nodes: Array[Dictionary] = []
var current_node_index: int = 0


func has_nodes() -> bool:
	return not dialogue_nodes.is_empty()


func start_dialogue(interactor: Node) -> void:
	if dialogue_nodes.is_empty():
		return
	current_node_index = 0
	_display_node(current_node_index, interactor)


func select_choice(choice_index: int, interactor: Node) -> void:
	if current_node_index < 0 or current_node_index >= dialogue_nodes.size():
		QuestManager.close_dialogue_or_note()
		return

	var node_data: Dictionary = dialogue_nodes[current_node_index]
	var available: Array[Dictionary] = get_available_choices(node_data, interactor)

	if choice_index < 0 or choice_index >= available.size():
		QuestManager.close_dialogue_or_note()
		return

	var chosen: Dictionary = available[choice_index]

	var grant_id: String = str(chosen.get("grant_item_id", ""))
	if not grant_id.is_empty():
		var grant_name: String = str(chosen.get("grant_item_name", ""))
		if grant_name.is_empty():
			grant_name = grant_id
		var inv := _get_inventory(interactor)
		if inv:
			inv.add_item(grant_id, grant_name, "", InventoryComponent.ItemCategory.KEY_ITEM, 1)
		else:
			QuestManager.add_key_item(grant_id)
		QuestManager.show_hud_message("Получено: %s" % grant_name, 3.5)

	if bool(chosen.get("advance_quest_stage", false)):
		var target_stage: int = int(chosen.get("target_quest_stage", QuestManager.QuestStage.FOREST_PARK))
		if not QuestManager.is_stage_at_least(target_stage):
			QuestManager.set_quest_stage(target_stage)

	var next_idx: int = int(chosen.get("next_node_index", -1))
	if next_idx >= 0 and next_idx < dialogue_nodes.size():
		current_node_index = next_idx
		_display_node(current_node_index, interactor)
	else:
		QuestManager.close_dialogue_or_note()


func get_available_choices(node_data: Dictionary, interactor: Node) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var choices: Array = node_data.get("choices", [])
	for c in choices:
		if c is Dictionary and is_choice_available(c, interactor):
			result.append(c)
	return result


func is_choice_available(choice: Dictionary, interactor: Node) -> bool:
	var req_item: String = str(choice.get("required_key_item_id", ""))
	if not req_item.is_empty():
		var has_item := QuestManager.has_key_item(req_item)
		if not has_item:
			var inv := _get_inventory(interactor)
			if inv:
				has_item = inv.has_item(req_item)
		if not has_item:
			return false

	if bool(choice.get("require_quest_stage", false)):
		var req_stage: int = int(choice.get("required_stage", QuestManager.QuestStage.STATION))
		if not QuestManager.is_stage_at_least(req_stage):
			return false

	return true


func _display_node(node_index: int, interactor: Node) -> void:
	if node_index < 0 or node_index >= dialogue_nodes.size():
		return

	var node_data: Dictionary = dialogue_nodes[node_index]
	var available: Array[Dictionary] = get_available_choices(node_data, interactor)
	var labels: Array[String] = []
	for c in available:
		labels.append(str(c.get("choice_text", "")))

	if labels.is_empty():
		labels.append("Завершить разговор")

	QuestManager.show_dialogue(self, speaker_name, str(node_data.get("npc_text", "")), labels)


func _get_inventory(interactor: Node) -> InventoryComponent:
	if interactor and is_instance_valid(interactor):
		if "inventory_component" in interactor and interactor.inventory_component:
			return interactor.inventory_component
		var node := interactor.find_child("InventoryComponent", true, false)
		if node is InventoryComponent:
			return node
	return null
