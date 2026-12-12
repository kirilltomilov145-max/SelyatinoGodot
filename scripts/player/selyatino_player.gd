class_name SelyatinoPlayer
extends CharacterBody3D

signal nearby_prompt_changed(prompt_text: String)

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.8
@export var jump_velocity: float = 4.6
@export var mouse_sensitivity: float = 0.0022
@export var enable_head_bob: bool = true
@export var head_bob_frequency: float = 10.0
@export var head_bob_amplitude: float = 0.032

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interaction_component: RayCast3D = $Head/Camera3D/InteractionComponent
@onready var inventory_component: Node = $InventoryComponent
@onready var flashlight: SpotLight3D = get_node_or_null("Head/Camera3D/Flashlight")

var is_driving: bool = false
var active_vehicle: Node = null
var nearby_vehicle: Node = null
var _default_camera_pos: Vector3 = Vector3.ZERO
var _head_bob_timer: float = 0.0
var _pitch: float = 0.0
var _gravity: float = 9.8


func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	if camera:
		_default_camera_pos = camera.position
		camera.current = true
	if interaction_component and active_player_valid():
		interaction_component.add_exception(self)
	if flashlight:
		flashlight.visible = false
	QuestManager.register_player(self)
	if not DisplayServer.get_name().to_lower().contains("headless"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func active_player_valid() -> bool:
	return is_inside_tree()


func set_nearby_vehicle(vehicle: Node) -> void:
	nearby_vehicle = vehicle
	if not is_driving and nearby_vehicle and nearby_vehicle.has_method("get_interaction_prompt"):
		nearby_prompt_changed.emit(str(nearby_vehicle.get_interaction_prompt()))


func clear_nearby_vehicle(vehicle: Node) -> void:
	if nearby_vehicle == vehicle:
		nearby_vehicle = null
		nearby_prompt_changed.emit("")


func get_combined_interaction_prompt() -> String:
	if is_driving:
		return ""
	if interaction_component and interaction_component.has_method("get_focused_prompt"):
		var ray_prompt: String = interaction_component.get_focused_prompt()
		if not ray_prompt.is_empty():
			return ray_prompt
	if nearby_vehicle and is_instance_valid(nearby_vehicle) and nearby_vehicle.has_method("get_interaction_prompt"):
		return str(nearby_vehicle.get_interaction_prompt())
	return ""


func _unhandled_input(event: InputEvent) -> void:
	if is_driving:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if not QuestManager.is_dialogue_open() and not QuestManager.is_note_open:
			rotate_y(-event.relative.x * mouse_sensitivity)
			_pitch = clampf(_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-82.0), deg_to_rad(82.0))
			if head:
				head.rotation.x = _pitch

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not QuestManager.is_dialogue_open() and not QuestManager.is_note_open:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not DisplayServer.get_name().to_lower().contains("headless"):
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if event.is_action_pressed("inventory"):
		QuestManager.toggle_inventory()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("close_ui"):
		if QuestManager.is_dialogue_open() or QuestManager.is_note_open:
			QuestManager.close_dialogue_or_note()
		elif QuestManager.is_inventory_open:
			QuestManager.toggle_inventory()
		elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_viewport().set_input_as_handled()
		return

	if QuestManager.is_dialogue_open():
		if event.is_action_pressed("dialogue_choice_1"):
			QuestManager.select_dialogue_choice(0)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("dialogue_choice_2"):
			QuestManager.select_dialogue_choice(1)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("dialogue_choice_3"):
			QuestManager.select_dialogue_choice(2)
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("interact"):
		if QuestManager.is_note_open:
			QuestManager.close_dialogue_or_note()
			get_viewport().set_input_as_handled()
			return
		if QuestManager.is_dialogue_open():
			return
		if interaction_component and interaction_component.try_interact(self):
			get_viewport().set_input_as_handled()
			return
		if nearby_vehicle and is_instance_valid(nearby_vehicle) and nearby_vehicle.has_method("on_interact"):
			nearby_vehicle.on_interact(self)
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("toggle_headlights") and flashlight:
		flashlight.visible = not flashlight.visible
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if is_driving:
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump") and not QuestManager.is_dialogue_open() and not QuestManager.is_note_open:
		velocity.y = jump_velocity

	var input_dir := Vector2.ZERO
	if not QuestManager.is_dialogue_open() and not QuestManager.is_note_open:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")

	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var current_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed

	if direction != Vector3.ZERO:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed * delta * 10.0)
		velocity.z = move_toward(velocity.z, 0.0, current_speed * delta * 10.0)

	move_and_slide()
	_update_head_bob(delta)


func _update_head_bob(delta: float) -> void:
	if not enable_head_bob or not camera:
		return

	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and horiz_speed > 0.25:
		var speed_ratio := clampf(horiz_speed / maxf(walk_speed, 0.1), 0.5, 1.8)
		_head_bob_timer += delta * head_bob_frequency * speed_ratio
		var offset_y := sin(_head_bob_timer) * head_bob_amplitude
		var offset_x := cos(_head_bob_timer * 0.5) * (head_bob_amplitude * 0.4)
		var target_pos := _default_camera_pos + Vector3(offset_x, offset_y, 0.0)
		camera.position = camera.position.lerp(target_pos, clampf(delta * 12.0, 0.0, 1.0))
	else:
		_head_bob_timer = 0.0
		camera.position = camera.position.lerp(_default_camera_pos, clampf(delta * 10.0, 0.0, 1.0))


func enter_vehicle(vehicle: Node) -> void:
	is_driving = true
	active_vehicle = vehicle
	velocity = Vector3.ZERO
	visible = false
	set_physics_process(false)
	var col := get_node_or_null("CollisionShape3D")
	if col:
		col.disabled = true
	if interaction_component:
		interaction_component.enabled = false
		interaction_component.focus_changed.emit("")
	nearby_prompt_changed.emit("")
	if camera:
		camera.current = false


func exit_vehicle(exit_global_pos: Vector3) -> void:
	global_position = exit_global_pos
	velocity = Vector3.ZERO
	is_driving = false
	active_vehicle = null
	visible = true
	set_physics_process(true)
	var col := get_node_or_null("CollisionShape3D")
	if col:
		col.disabled = false
	if interaction_component:
		interaction_component.enabled = true
	if camera:
		camera.current = true
	if nearby_vehicle and is_instance_valid(nearby_vehicle) and nearby_vehicle.has_method("get_interaction_prompt"):
		nearby_prompt_changed.emit(str(nearby_vehicle.get_interaction_prompt()))
