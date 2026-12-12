class_name InventoryComponent
extends Node

enum ItemCategory {
	KEY_ITEM = 0,
	NOTE = 1,
	CONSUMABLE = 2,
	QUEST_PROP = 3,
}

signal inventory_updated(items: Array)
signal item_added(item: Dictionary)

@export var max_slots: int = 16

var items: Array[Dictionary] = []


func add_item(
	item_id: String,
	display_name: String,
	description: String = "",
	category: int = ItemCategory.KEY_ITEM,
	quantity: int = 1
) -> bool:
	if item_id.is_empty() or quantity <= 0:
		return false

	for i in range(items.size()):
		if items[i]["id"] == item_id:
			items[i]["quantity"] += quantity
			item_added.emit(items[i])
			inventory_updated.emit(items)
			return true

	if items.size() >= max_slots:
		return false

	var slot: Dictionary = {
		"id": item_id,
		"display_name": item_id if display_name.is_empty() else display_name,
		"description": description,
		"category": category,
		"quantity": quantity,
	}
	items.append(slot)

	if category == ItemCategory.KEY_ITEM or category == ItemCategory.QUEST_PROP:
		QuestManager.add_key_item(item_id)

	item_added.emit(slot)
	inventory_updated.emit(items)
	return true


func remove_item(item_id: String, quantity: int = 1) -> bool:
	if item_id.is_empty() or quantity <= 0:
		return false

	for i in range(items.size()):
		if items[i]["id"] == item_id:
			if items[i]["quantity"] < quantity:
				return false
			items[i]["quantity"] -= quantity
			if items[i]["quantity"] <= 0:
				items.remove_at(i)
			inventory_updated.emit(items)
			return true
	return false


func has_item(item_id: String, min_quantity: int = 1) -> bool:
	return get_item_count(item_id) >= min_quantity


func get_item_count(item_id: String) -> int:
	for slot in items:
		if slot["id"] == item_id:
			return int(slot["quantity"])
	return 0


func get_items() -> Array[Dictionary]:
	return items


func get_formatted_inventory_text() -> String:
	var lines: PackedStringArray = []
	if items.is_empty():
		lines.append("Рюкзак пуст")
	else:
		for slot in items:
			var line: String = "• %s" % slot["display_name"]
			if int(slot["quantity"]) > 1:
				line += " (x%d)" % int(slot["quantity"])
			lines.append(line)

	if not QuestManager.read_notes.is_empty():
		lines.append("")
		lines.append("Записки (%d):" % QuestManager.read_notes.size())
		for note_entry in QuestManager.read_notes:
			lines.append("• %s" % note_entry.get("title", "Записка"))

	return "\n".join(lines)
