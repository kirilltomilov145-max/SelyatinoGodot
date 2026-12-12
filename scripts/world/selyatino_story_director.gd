class_name SelyatinoStoryDirector
extends Node

@export var b_show_intro_notification: bool = true
@export var intro_notification: String = "Электричка ушла. Нужно перейти пути и добраться до ДК «Мечта»."


func _ready() -> void:
	if b_show_intro_notification and not intro_notification.is_empty():
		_send_intro_delayed()


func _send_intro_delayed() -> void:
	if not is_inside_tree():
		return
	var tree := get_tree()
	if not tree:
		return
	await tree.create_timer(0.8).timeout
	if not is_inside_tree():
		return
	QuestManager.show_hud_message(intro_notification, 6.0)
