class_name SelyatinoVehicle
extends VehicleBody3D

@export var vehicle_name: String = "ВАЗ-2107"
@export var max_engine_force: float = 2850.0
@export var max_reverse_force: float = 1650.0
@export var max_brake_force: float = 55.0
@export var handbrake_force: float = 95.0
@export var max_speed_kmh: float = 85.0
@export var max_steer_angle_deg: float = 32.0
@export var steer_speed: float = 3.2
@export var mouse_sensitivity: float = 0.0022

var stored_driver: Node = null
var _current_steer: float = 0.0
var _camera_pitch: float = -0.06
var _camera_yaw: float = 0.0
var _use_third_person: bool = false
var _headlights_on: bool = false
var _is_braking: bool = false
var _enter_cooldown: float = 0.0

var interior_camera: Camera3D = null
var third_person_boom: Node3D = null
var third_person_camera: Camera3D = null
var driver_camera: Camera3D = null
var left_headlight: SpotLight3D = null
var right_headlight: SpotLight3D = null
var brake_glow_light: OmniLight3D = null
var driver_door_area: Area3D = null

var _steering_wheel: Node3D = null
var _steering_wheel_base_rot: Vector3 = Vector3.ZERO
var _headlight_mat: StandardMaterial3D = null
var _taillight_mat: StandardMaterial3D = null

var _wheel_fl: VehicleWheel3D = null
var _wheel_fr: VehicleWheel3D = null
var _wheel_rl: VehicleWheel3D = null
var _wheel_rr: VehicleWheel3D = null


func _ready() -> void:
	mass = 1050.0
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, 0.36, -0.05)
	linear_damp = 0.08
	angular_damp = 0.35

	_bind_nodes()
	_setup_wheels()
	_setup_door_trigger()
	_setup_cameras()
	_cache_emissive_materials()
	_set_headlights(false)
	_update_taillights(false)


func _bind_nodes() -> void:
	left_headlight = get_node_or_null("LeftHeadlight")
	right_headlight = get_node_or_null("RightHeadlight")
	brake_glow_light = get_node_or_null("BrakeGlowLight")
	interior_camera = get_node_or_null("InteriorCamera")
	third_person_boom = get_node_or_null("ThirdPersonBoom")
	if third_person_boom:
		third_person_camera = third_person_boom.get_node_or_null("ThirdPersonCamera")
	if not interior_camera:
		interior_camera = get_node_or_null("DriverCamera")
	driver_camera = interior_camera

	var model := get_node_or_null("Model")
	if model:
		_steering_wheel = model.get_node_or_null("Steering_Wheel")
		if not _steering_wheel:
			_steering_wheel = model.get_node_or_null("Steering")
		if _steering_wheel:
			_steering_wheel_base_rot = _steering_wheel.rotation


func _setup_wheels() -> void:
	_wheel_fl = get_node_or_null("WheelFL")
	_wheel_fr = get_node_or_null("WheelFR")
	_wheel_rl = get_node_or_null("WheelRL")
	_wheel_rr = get_node_or_null("WheelRR")

	var model := get_node_or_null("Model")
	var pairs := [
		[_wheel_fl, "Wheel_FL"],
		[_wheel_fr, "Wheel_FR"],
		[_wheel_rl, "Wheel_RL"],
		[_wheel_rr, "Wheel_RR"],
	]
	for p in pairs:
		var wh: VehicleWheel3D = p[0]
		var mesh_name: String = p[1]
		if wh and model:
			var mesh_node := model.get_node_or_null(mesh_name)
			if mesh_node and mesh_node.get_parent() != wh:
				mesh_node.owner = null
				mesh_node.get_parent().remove_child(mesh_node)
				wh.add_child(mesh_node)
				mesh_node.position = Vector3.ZERO
				mesh_node.rotation = Vector3.ZERO


func _setup_door_trigger() -> void:
	driver_door_area = get_node_or_null("DriverDoorArea")
	if driver_door_area:
		if not driver_door_area.body_entered.is_connected(_on_door_area_body_entered):
			driver_door_area.body_entered.connect(_on_door_area_body_entered)
		if not driver_door_area.body_exited.is_connected(_on_door_area_body_exited):
			driver_door_area.body_exited.connect(_on_door_area_body_exited)


func _setup_cameras() -> void:
	if interior_camera:
		interior_camera.current = false
	if third_person_camera:
		third_person_camera.current = false


func _cache_emissive_materials() -> void:
	var model := get_node_or_null("Model")
	if not model:
		return
	var hl_mesh := model.get_node_or_null("Headlights_Emissive") as MeshInstance3D
	if hl_mesh and hl_mesh.mesh and hl_mesh.mesh.get_surface_count() > 0:
		var mat := hl_mesh.mesh.surface_get_material(0)
		if mat is StandardMaterial3D:
			_headlight_mat = mat.duplicate() as StandardMaterial3D
			hl_mesh.set_surface_override_material(0, _headlight_mat)
	var tl_mesh := model.get_node_or_null("Taillights_Emissive") as MeshInstance3D
	if tl_mesh and tl_mesh.mesh and tl_mesh.mesh.get_surface_count() > 0:
		var mat := tl_mesh.mesh.surface_get_material(0)
		if mat is StandardMaterial3D:
			_taillight_mat = mat.duplicate() as StandardMaterial3D
			tl_mesh.set_surface_override_material(0, _taillight_mat)


func _on_door_area_body_entered(body: Node) -> void:
	if stored_driver:
		return
	if body is SelyatinoPlayer and body.has_method("set_nearby_vehicle"):
		body.set_nearby_vehicle(self)


func _on_door_area_body_exited(body: Node) -> void:
	if body is SelyatinoPlayer and body.has_method("clear_nearby_vehicle"):
		body.clear_nearby_vehicle(self)


func _unhandled_input(event: InputEvent) -> void:
	if not stored_driver:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if _use_third_person and third_person_boom:
			_camera_yaw = wrapf(_camera_yaw - event.relative.x * mouse_sensitivity, -PI, PI)
			_camera_pitch = clampf(_camera_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-42.0), deg_to_rad(12.0))
			third_person_boom.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)
		elif interior_camera:
			_camera_yaw = clampf(_camera_yaw - event.relative.x * mouse_sensitivity, deg_to_rad(-115.0), deg_to_rad(115.0))
			_camera_pitch = clampf(_camera_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-35.0), deg_to_rad(28.0))
			interior_camera.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)
		return

	if event.is_action_pressed("inventory"):
		QuestManager.toggle_inventory()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_headlights"):
		_set_headlights(not _headlights_on)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_camera"):
		_toggle_camera_mode()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("interact"):
		if _enter_cooldown <= 0.0:
			exit_vehicle()
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if _enter_cooldown > 0.0:
		_enter_cooldown = maxf(0.0, _enter_cooldown - delta)

	if not stored_driver:
		engine_force = 0.0
		brake = 30.0
		steering = move_toward(steering, 0.0, steer_speed * delta)
		_update_taillights(false)
		return

	var forward_vel := -linear_velocity.dot(global_transform.basis.z)
	var speed_kmh := absf(forward_vel) * 3.6

	var throttle := 0.0
	if Input.is_action_pressed("move_forward"):
		throttle += 1.0
	if Input.is_action_pressed("move_backward"):
		throttle -= 1.0

	var steer_input := 0.0
	if Input.is_action_pressed("move_left"):
		steer_input += 1.0
	if Input.is_action_pressed("move_right"):
		steer_input -= 1.0

	var speed_factor := lerpf(1.0, 0.42, clampf(speed_kmh / 75.0, 0.0, 1.0))
	var target_steer := steer_input * deg_to_rad(max_steer_angle_deg) * speed_factor
	_current_steer = move_toward(_current_steer, target_steer, steer_speed * delta)
	steering = _current_steer

	if _steering_wheel:
		_steering_wheel.rotation.z = _steering_wheel_base_rot.z + (_current_steer * 8.5)

	var braking_now := false
	var handbrake_now := Input.is_action_pressed("jump")

	if handbrake_now:
		engine_force = 0.0
		brake = handbrake_force
		braking_now = true
	elif throttle > 0.0:
		if forward_vel < -0.6:
			engine_force = 0.0
			brake = max_brake_force
			braking_now = true
		else:
			brake = 0.0
			if speed_kmh < max_speed_kmh:
				engine_force = -throttle * max_engine_force
			else:
				engine_force = 0.0
	elif throttle < 0.0:
		if forward_vel > 0.8:
			engine_force = 0.0
			brake = max_brake_force
			braking_now = true
		else:
			brake = 0.0
			if speed_kmh < 28.0:
				engine_force = -throttle * max_reverse_force
			else:
				engine_force = 0.0
	else:
		engine_force = 0.0
		brake = 2.8 if speed_kmh > 0.5 else 6.0

	_update_taillights(braking_now)


func get_speed_kmh() -> float:
	return absf(-linear_velocity.dot(global_transform.basis.z)) * 3.6


func is_third_person() -> bool:
	return _use_third_person


func are_headlights_on() -> bool:
	return _headlights_on


func get_interaction_prompt() -> String:
	if stored_driver:
		return ""
	return "[E] Сесть за руль %s" % vehicle_name


func on_interact(interactor: Node) -> void:
	if stored_driver or not interactor:
		return

	stored_driver = interactor
	_enter_cooldown = 0.28
	sleeping = false

	if stored_driver.has_method("enter_vehicle"):
		stored_driver.enter_vehicle(self)

	_use_third_person = false
	_apply_active_camera(true)
	_set_headlights(true)
	QuestManager.show_hud_message("WASD — ехать, [Space] — ручник, [C] — камера, [F] — фары, [E] — выйти", 4.5)


func exit_vehicle() -> void:
	if not stored_driver:
		return

	var driver_ref := stored_driver
	stored_driver = null
	engine_force = 0.0
	brake = 40.0
	steering = 0.0
	_current_steer = 0.0
	if _steering_wheel:
		_steering_wheel.rotation = _steering_wheel_base_rot

	if interior_camera:
		interior_camera.current = false
	if third_person_camera:
		third_person_camera.current = false

	_set_headlights(false)
	_update_taillights(false)

	var exit_pos := _compute_safe_exit_position()
	if driver_ref.has_method("exit_vehicle"):
		driver_ref.exit_vehicle(exit_pos)


func _compute_safe_exit_position() -> Vector3:
	var candidate_offsets: Array[Vector3] = [
		Vector3(-1.62, 0.20, -0.05),  # next to driver door (left)
		Vector3(1.62, 0.20, -0.05),   # passenger side fallback
		Vector3(0.0, 0.25, 2.75),     # rear fallback
	]
	var space := get_world_3d().direct_space_state
	for off: Vector3 in candidate_offsets:
		var world_pt: Vector3 = global_transform * off
		if space:
			var query := PhysicsRayQueryParameters3D.create(global_position + Vector3(0.0, 0.85, 0.0), world_pt + Vector3(0.0, 0.5, 0.0))
			query.exclude = [self]
			query.collision_mask = 1
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				return world_pt
		else:
			return world_pt
	return global_transform * candidate_offsets[0]


func _toggle_camera_mode() -> void:
	_use_third_person = not _use_third_person
	_apply_active_camera(true)
	QuestManager.show_hud_message("Камера: вид от 3-го лица" if _use_third_person else "Камера: вид из салона", 1.8)


func _apply_active_camera(reset_angles: bool) -> void:
	if reset_angles:
		_camera_yaw = 0.0
		_camera_pitch = -0.06 if not _use_third_person else -0.14

	if _use_third_person and third_person_camera:
		if interior_camera:
			interior_camera.current = false
		if third_person_boom:
			third_person_boom.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)
		third_person_camera.current = true
		driver_camera = third_person_camera
	elif interior_camera:
		if third_person_camera:
			third_person_camera.current = false
		interior_camera.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)
		interior_camera.current = true
		driver_camera = interior_camera


func _set_headlights(enabled_state: bool) -> void:
	_headlights_on = enabled_state
	if left_headlight:
		left_headlight.visible = enabled_state
	if right_headlight:
		right_headlight.visible = enabled_state
	if _headlight_mat:
		_headlight_mat.emission_enabled = true
		_headlight_mat.emission_energy_multiplier = 4.2 if enabled_state else 0.25


func _update_taillights(braking: bool) -> void:
	_is_braking = braking
	if brake_glow_light:
		brake_glow_light.visible = braking or _headlights_on
		brake_glow_light.light_energy = 1.8 if braking else 0.45
	if _taillight_mat:
		_taillight_mat.emission_enabled = true
		if braking:
			_taillight_mat.emission_energy_multiplier = 4.8
		elif _headlights_on:
			_taillight_mat.emission_energy_multiplier = 1.2
		else:
			_taillight_mat.emission_energy_multiplier = 0.20
