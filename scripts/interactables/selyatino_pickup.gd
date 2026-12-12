class_name SelyatinoPickup
extends Node3D

@export var item_id: String = ""
@export var item_display_name: String = "Предмет"
@export_multiline var item_description: String = ""
@export var item_category: int = 0 # InventoryComponent.ItemCategory.KEY_ITEM
@export var quantity: int = 1
@export var b_is_note_only: bool = false
@export var b_advance_quest_on_pickup: bool = false
@export var target_quest_stage: int = 0


func get_interaction_prompt() -> String:
	var verb := "Прочитать" if b_is_note_only else "Взять"
	return "[E] %s: %s" % [verb, item_display_name]


func on_interact(interactor: Node) -> void:
	if b_is_note_only:
		QuestManager.show_note(item_display_name, item_description)
		return

	var inv: InventoryComponent = null
	if interactor and is_instance_valid(interactor):
		if "inventory_component" in interactor and interactor.inventory_component:
			inv = interactor.inventory_component
		else:
			var node := interactor.find_child("InventoryComponent", true, false)
			if node is InventoryComponent:
				inv = node

	if inv:
		inv.add_item(item_id, item_display_name, item_description, item_category, quantity)
	else:
		QuestManager.add_key_item(item_id)

	QuestManager.show_hud_message("Подобрано: %s" % item_display_name, 3.5)

	if b_advance_quest_on_pickup and not QuestManager.is_stage_at_least(target_quest_stage):
		QuestManager.set_quest_stage(target_quest_stage)

	queue_free()
