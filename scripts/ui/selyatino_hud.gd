class_name SelyatinoHUD
extends CanvasLayer

@onready var crosshair: ColorRect = $Crosshair
@onready var zone_label: Label = $TopLeft/VBox/ZoneLabel
@onready var objective_label: Label = $TopLeft/VBox/ObjectiveLabel
@onready var prompt_panel: PanelContainer = $CenterPrompt
@onready var prompt_label: Label = $CenterPrompt/PromptLabel
@onready var notification_panel: PanelContainer = $TopNotification
@onready var notification_label: Label = $TopNotification/NotificationLabel
@onready var inventory_panel: PanelContainer = $InventoryPanel
@onready var inventory_label: Label = $InventoryPanel/VBox/InventoryContent
@onready var note_panel: PanelContainer = $NotePanel
@onready var note_title: Label = $NotePanel/VBox/NoteTitle
@onready var note_body: Label = $NotePanel/VBox/NoteBody
@onready var dialogue_panel: PanelContainer = $DialoguePanel
@onready var dialogue_speaker: Label = $DialoguePanel/VBox/SpeakerLabel
@onready var dialogue_body: Label = $DialoguePanel/VBox/BodyLabel
@onready var choices_container: VBoxContainer = $DialoguePanel/VBox/ChoicesContainer

var _notification_timer: float = 0.0
var _progress_label: Label = null
var _vehicle_panel: PanelContainer = null
var _vehicle_speed_label: Label = null


func _ready() -> void:
	prompt_panel.visible = false
	notification_panel.visible = false
	inventory_panel.visible = false
	note_panel.visible = false
	dialogue_panel.visible = false

	_setup_styles()
	_setup_vehicle_hud()
	_refresh_objective_display()
	zone_label.text = QuestManager.current_zone_name

	QuestManager.objective_changed.connect(_on_objective_changed)
	QuestManager.quest_stage_changed.connect(_on_quest_stage_changed)
	QuestManager.zone_changed.connect(_on_zone_changed)
	QuestManager.hud_message_requested.connect(_on_hud_message)
	QuestManager.note_requested.connect(_on_note_requested)
	QuestManager.dialogue_requested.connect(_on_dialogue_requested)
	QuestManager.ui_closed.connect(_on_ui_closed)
	QuestManager.inventory_toggled.connect(_on_inventory_toggled)
	QuestManager.player_registered.connect(_on_player_registered)

	if QuestManager.active_player:
		_on_player_registered(QuestManager.active_player)


func _setup_styles() -> void:
	var dark_bg := StyleBoxFlat.new()
	dark_bg.bg_color = Color(0.05, 0.07, 0.10, 0.80)
	dark_bg.border_color = Color(0.96, 0.78, 0.35, 0.35)
	dark_bg.set_border_width_all(1)
	dark_bg.set_corner_radius_all(6)
	dark_bg.set_content_margin_all(12)

	for panel in [$TopLeft, prompt_panel, notification_panel, inventory_panel, note_panel, dialogue_panel]:
		if panel is PanelContainer:
			panel.add_theme_stylebox_override("panel", dark_bg)

	var top_left_vbox := get_node_or_null("TopLeft/VBox")
	if top_left_vbox:
		_progress_label = Label.new()
		_progress_label.add_theme_font_size_override("font_size", 12)
		_progress_label.add_theme_color_override("font_color", Color(0.72, 0.76, 0.82))
		_progress_label.text = "[WASD] Ходьба  [Shift] Бег  [E] Действие  [F] Фонарик  [Tab] Рюкзак"
		top_left_vbox.add_child(_progress_label)


func _setup_vehicle_hud() -> void:
	_vehicle_panel = PanelContainer.new()
	_vehicle_panel.name = "VehiclePanel"
	_vehicle_panel.visible = false
	_vehicle_panel.anchors_preset = Control.PRESET_BOTTOM_RIGHT
	_vehicle_panel.anchor_left = 1.0
	_vehicle_panel.anchor_top = 1.0
	_vehicle_panel.anchor_right = 1.0
	_vehicle_panel.anchor_bottom = 1.0
	_vehicle_panel.offset_left = -350.0
	_vehicle_panel.offset_top = -104.0
	_vehicle_panel.offset_right = -24.0
	_vehicle_panel.offset_bottom = -24.0
	_vehicle_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.10, 0.82)
	style.border_color = Color(0.96, 0.78, 0.35, 0.45)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(12)
	_vehicle_panel.add_theme_stylebox_override("panel", style)

	_vehicle_speed_label = Label.new()
	_vehicle_speed_label.add_theme_font_size_override("font_size", 15)
	_vehicle_speed_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65))
	_vehicle_panel.add_child(_vehicle_speed_label)
	add_child(_vehicle_panel)


func _process(delta: float) -> void:
	if _notification_timer > 0.0:
		_notification_timer -= delta
		if _notification_timer <= 0.0:
			notification_panel.visible = false

	var p := QuestManager.active_player
	if p and is_instance_valid(p) and "is_driving" in p and p.is_driving and p.active_vehicle:
		var v: Node = p.active_vehicle
		crosshair.visible = false
		_vehicle_panel.visible = true
		var kmh := int(round(v.get_speed_kmh())) if v.has_method("get_speed_kmh") else 0
		var cam_mode := "От 3-го лица" if (v.has_method("is_third_person") and v.is_third_person()) else "В салоне"
		var lights_str := "ВКЛ" if (v.has_method("are_headlights_on") and v.are_headlights_on()) else "ВЫКЛ"
		_vehicle_speed_label.text = "ВАЗ-2107  •  %d км/ч\nКамера [C]: %s  |  Фары [F]: %s\n[Space] Ручник   [E] Выйти" % [kmh, cam_mode, lights_str]
	else:
		if _vehicle_panel:
			_vehicle_panel.visible = false
		if not QuestManager.is_dialogue_open() and not QuestManager.is_note_open:
			crosshair.visible = true


func _on_player_registered(player: Node) -> void:
	var interact_comp: Node = player.find_child("InteractionComponent", true, false)
	if interact_comp and interact_comp.has_signal("focus_changed"):
		if not interact_comp.focus_changed.is_connected(_on_interaction_focus_changed):
			interact_comp.focus_changed.connect(_on_interaction_focus_changed)
	if player.has_signal("nearby_prompt_changed"):
		if not player.nearby_prompt_changed.is_connected(_on_nearby_prompt_changed):
			player.nearby_prompt_changed.connect(_on_nearby_prompt_changed)
	var inv_comp: Node = player.find_child("InventoryComponent", true, false)
	if inv_comp and inv_comp.has_signal("inventory_updated"):
		if not inv_comp.inventory_updated.is_connected(_on_inventory_updated):
			inv_comp.inventory_updated.connect(_on_inventory_updated)


func _on_inventory_updated(_items: Array) -> void:
	if inventory_panel.visible:
		_refresh_inventory_text()


func _on_interaction_focus_changed(_prompt_text: String) -> void:
	_refresh_combined_prompt()


func _on_nearby_prompt_changed(_prompt_text: String) -> void:
	_refresh_combined_prompt()


func _refresh_combined_prompt() -> void:
	if QuestManager.is_dialogue_open() or QuestManager.is_note_open:
		prompt_panel.visible = false
		return
	var prompt_text := ""
	var p := QuestManager.active_player
	if p and is_instance_valid(p) and p.has_method("get_combined_interaction_prompt"):
		prompt_text = str(p.get_combined_interaction_prompt())
	if prompt_text.is_empty():
		prompt_panel.visible = false
	else:
		prompt_label.text = prompt_text
		prompt_panel.visible = true


func _on_zone_changed(new_zone: String) -> void:
	zone_label.text = new_zone


func _on_objective_changed(_new_objective: String) -> void:
	_refresh_objective_display()


func _on_quest_stage_changed(_new_stage: int) -> void:
	_refresh_objective_display()


func _refresh_objective_display() -> void:
	var stage_num := mini(QuestManager.current_stage, 4)
	objective_label.text = "Цель (%d/4): %s" % [stage_num, QuestManager.current_objective]


func _on_hud_message(message: String, duration: float) -> void:
	notification_label.text = message
	notification_panel.visible = true
	_notification_timer = maxf(duration, 1.0)


func _on_note_requested(title: String, body: String) -> void:
	prompt_panel.visible = false
	crosshair.visible = false
	note_title.text = title
	note_body.text = body
	note_panel.visible = true
	if inventory_panel.visible:
		_refresh_inventory_text()


func _on_dialogue_requested(_dialogue_comp: Node, speaker: String, body: String, choices: Array) -> void:
	prompt_panel.visible = false
	crosshair.visible = false
	dialogue_speaker.text = speaker
	dialogue_body.text = body

	for child in choices_container.get_children():
		child.queue_free()

	for i in range(choices.size()):
		var choice_idx := i
		var btn := Button.new()
		btn.text = "[%d] %s" % [i + 1, choices[i]]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func(): QuestManager.select_dialogue_choice(choice_idx))
		choices_container.add_child(btn)

	dialogue_panel.visible = true
	if not DisplayServer.get_name().to_lower().contains("headless"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_ui_closed() -> void:
	note_panel.visible = false
	dialogue_panel.visible = false
	crosshair.visible = true
	if not DisplayServer.get_name().to_lower().contains("headless"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_refresh_combined_prompt()


func _on_inventory_toggled() -> void:
	inventory_panel.visible = QuestManager.is_inventory_open
	if inventory_panel.visible:
		_refresh_inventory_text()


func _refresh_inventory_text() -> void:
	var inv_text := "Рюкзак пуст"
	if QuestManager.active_player:
		var inv: Node = QuestManager.active_player.find_child("InventoryComponent", true, false)
		if inv and inv.has_method("get_formatted_inventory_text"):
			inv_text = inv.get_formatted_inventory_text()
	inventory_label.text = inv_text
