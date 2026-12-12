class_name SelyatinoNPC
extends Node3D

@export var npc_name: String = "Сторож Петрович"
@export var is_petrovich: bool = true
@export var dialogue_lines: Array[String] = []
@export var b_advance_quest_stage_on_talk: bool = false
@export var target_quest_stage: int = 2

var dialogue_component: DialogueComponent = null
var current_line_index: int = 0
var b_quest_advanced: bool = false


func _ready() -> void:
	dialogue_component = find_child("DialogueComponent", true, false)
	if not dialogue_component:
		dialogue_component = DialogueComponent.new()
		dialogue_component.name = "DialogueComponent"
		add_child(dialogue_component)

	if is_petrovich:
		configure_as_petrovich()


func configure_as_petrovich() -> void:
	if not dialogue_component:
		return

	npc_name = "Сторож Петрович"
	dialogue_component.speaker_name = npc_name
	dialogue_component.dialogue_nodes.clear()

	# Node 0: Initial greeting
	var node0 := {
		"npc_text": "Вечер добрый. Поздно ты в ДК «Мечта» забрёл. Станцию уже замело?",
		"choices": [
			{
				"choice_text": "Ищу дорогу к остановке на Киевском шоссе. Вот мой пропуск.",
				"required_key_item_id": "Key_SelyatinoPass",
				"next_node_index": 1,
			},
			{
				"choice_text": "Что тут происходит вечером в посёлке?",
				"next_node_index": 2,
			},
			{
				"choice_text": "Я ещё зайду позже.",
				"next_node_index": -1,
			}
		]
	}
	dialogue_component.dialogue_nodes.append(node0)

	# Node 1: Pass shown, unlocks forest park
	var node1 := {
		"npc_text": "Ого, настоящий селятинский пропуск! Держи ключ от калитки за ДК — выйдешь прямо в лесопарк к Киевскому шоссе.",
		"choices": [
			{
				"choice_text": "Спасибо, Петрович! Пойду через лесопарк.",
				"grant_item_id": "Key_ForestGate",
				"grant_item_name": "Ключ от калитки лесопарка",
				"advance_quest_stage": true,
				"target_quest_stage": QuestManager.QuestStage.FOREST_PARK,
				"next_node_index": -1,
			}
		]
	}
	dialogue_component.dialogue_nodes.append(node1)

	# Node 2: Lore / hint about pass
	var node2 := {
		"npc_text": "Да тихо у нас. Если потерял пропуск — посмотри во дворах у пятиэтажек или возле старых гаражей.",
		"choices": [
			{
				"choice_text": "Понятно, поищу во дворах.",
				"next_node_index": 0,
			}
		]
	}
	dialogue_component.dialogue_nodes.append(node2)


func get_interaction_prompt() -> String:
	return "[E] Поговорить (%s)" % npc_name


func on_interact(interactor: Node) -> void:
	if dialogue_component and dialogue_component.has_nodes():
		dialogue_component.speaker_name = npc_name
		dialogue_component.start_dialogue(interactor)
		return

	if not dialogue_lines.is_empty():
		var line := dialogue_lines[current_line_index]
		current_line_index = (current_line_index + 1) % dialogue_lines.size()
		QuestManager.show_hud_message("%s: %s" % [npc_name, line], 5.0)

	if b_advance_quest_stage_on_talk and not b_quest_advanced:
		b_quest_advanced = true
		QuestManager.set_quest_stage(target_quest_stage)
