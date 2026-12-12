class_name SelyatinoZoneTrigger
extends Area3D

@export var zone_display_name: String = "Станция Селятино"
@export var entry_notification: String = ""
@export var b_advance_quest_on_enter: bool = false
@export var expected_current_stage: int = 0
@export var next_stage: int = 1

var b_has_triggered_notification: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not _is_player_or_driven_vehicle(body):
		return

	QuestManager.set_zone_name(zone_display_name)

	if not b_has_triggered_notification and not entry_notification.is_empty():
		b_has_triggered_notification = true
		QuestManager.show_hud_message(entry_notification, 4.5)

	if b_advance_quest_on_enter:
		QuestManager.advance_if_at_stage(expected_current_stage, next_stage)


func _is_player_or_driven_vehicle(node: Node) -> bool:
	if node == QuestManager.active_player:
		return true
	if node is SelyatinoPlayer:
		return true
	if node is SelyatinoVehicle and node.stored_driver != null:
		return true
	return false
