extends Node

const EXPECTED_36_MODELS := [
	"SM_Station_Platform.fbx",
	"SM_Station_Canopy.fbx",
	"SM_Station_Pavilion.fbx",
	"SM_Station_Sign.fbx",
	"SM_Station_Bench.fbx",
	"SM_Trash_Bin.fbx",
	"SM_Railway_Track.fbx",
	"SM_Pedestrian_Crossing.fbx",
	"SM_Elektrichka_Car.fbx",
	"SM_Panelka_5Floor.fbx",
	"SM_Panelka_9Floor.fbx",
	"SM_Brick_House_5Floor.fbx",
	"SM_Garage_Box.fbx",
	"SM_Playground_Swing.fbx",
	"SM_Playground_Sandbox.fbx",
	"SM_Playground_Slide.fbx",
	"SM_Concrete_Fence.fbx",
	"SM_Street_Lamp.fbx",
	"SM_VAZ_2107.fbx",
	"SM_Pass_Card.fbx",
	"SM_Square_Plaza.fbx",
	"SM_Square_Fountain.fbx",
	"SM_DK_Mechta.fbx",
	"SM_DK_Door.fbx",
	"SM_NPC_Guard.fbx",
	"SM_Hospital_RB5.fbx",
	"SM_Shopping_Center.fbx",
	"SM_Kiosk_Pavilion.fbx",
	"SM_Bench_Park.fbx",
	"SM_Forest_Gazebo.fbx",
	"SM_Pine_Tree_A.fbx",
	"SM_Pine_Tree_B.fbx",
	"SM_Birch_Tree.fbx",
	"SM_Highway_Kyivskoye.fbx",
	"SM_Bus_Stop_Pavilion.fbx",
	"SM_Road_Sign.fbx",
]


var _failed: bool = false


func _ready() -> void:
	call_deferred("_run_verification")


func _fail(msg: String) -> void:
	_failed = true
	printerr("[VERIFY FAIL] ", msg)
	get_tree().quit(1)


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)


func _run_verification() -> void:
	var map_ps: PackedScene = load("res://Map_Selyatino.tscn")
	_assert(map_ps != null, "Failed to load res://Map_Selyatino.tscn")

	var world := map_ps.instantiate()
	get_tree().root.add_child(world)
	await get_tree().process_frame
	await get_tree().physics_frame

	# 1. Verify all 36 FBX models are instantiated inside Map_Selyatino
	var found_fbx := {}
	var stack: Array = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if not n.scene_file_path.is_empty() and n.scene_file_path.ends_with(".fbx"):
			found_fbx[n.scene_file_path.get_file()] = true
		for c in n.get_children():
			stack.append(c)

	for m in EXPECTED_36_MODELS:
		_assert(found_fbx.has(m), "Missing FBX model in Map_Selyatino.tscn: %s" % m)
	print("[VERIFY] All 36 FBX models confirmed in Map_Selyatino.tscn")

	# 2. Verify core nodes & new Selyatino landmarks
	var player: SelyatinoPlayer = world.get_node_or_null("Player")
	var hud: SelyatinoHUD = world.get_node_or_null("HUD")
	var train: SelyatinoElektrichka = world.get_node_or_null("GameplayActors/Elektrichka")
	var car: SelyatinoVehicle = world.get_node_or_null("GameplayActors/VAZ2107")
	var petrovich: SelyatinoNPC = world.get_node_or_null("GameplayActors/PetrovichNPC")
	var pass_pickup: SelyatinoPickup = world.get_node_or_null("GameplayActors/Pickup_SelyatinoPass")
	var station_note: SelyatinoPickup = world.get_node_or_null("GameplayActors/Note_StationTimetable")
	var dk_door: SelyatinoDoor = world.get_node_or_null("GameplayActors/DK_Entrance_Door")
	var forest_gate: SelyatinoDoor = world.get_node_or_null("GameplayActors/ForestGate_Door")
	var bus_stop: SelyatinoInteractable = world.get_node_or_null("GameplayActors/BusStopFinale")
	var zone_courtyards: SelyatinoZoneTrigger = world.get_node_or_null("ZoneTriggers/ZoneTrigger_Courtyards")
	var zone_hospital: SelyatinoZoneTrigger = world.get_node_or_null("ZoneTriggers/ZoneTrigger_Hospital")
	var zone_mall: SelyatinoZoneTrigger = world.get_node_or_null("ZoneTriggers/ZoneTrigger_ShoppingCenter")
	var hospital_node := world.get_node_or_null("Zone_DKMechta/Hospital_RB5")
	var mall_node := world.get_node_or_null("Zone_DKMechta/ShoppingCenter_Selyatino")

	_assert(player != null and hud != null, "Player or HUD missing")
	_assert(train != null and car != null and petrovich != null, "Elektrichka, VAZ2107, or Petrovich missing")
	_assert(pass_pickup != null and station_note != null, "Pickup or Station note missing")
	_assert(dk_door != null and forest_gate != null and bus_stop != null, "Doors or BusStopFinale missing")
	_assert(zone_courtyards != null and zone_hospital != null and zone_mall != null, "Zone triggers missing")
	_assert(hospital_node != null and mall_node != null, "Hospital RB5 or Shopping Center missing")

	# 3. Verify player stands on Station Platform
	for _i in range(15):
		await get_tree().physics_frame
	_assert(player.is_on_floor(), "Player is not standing on floor at Station Platform!")
	_assert(QuestManager.current_stage == QuestManager.QuestStage.STATION, "Initial quest stage should be STATION")

	# 4. Verify VAZ-2107 VehicleBody3D structure, 4 VehicleWheel3Ds, Steering_Wheel, Cameras, Glass
	_assert(car is VehicleBody3D, "VAZ2107 must extend VehicleBody3D")
	var fl := car.get_node_or_null("WheelFL") as VehicleWheel3D
	var fr := car.get_node_or_null("WheelFR") as VehicleWheel3D
	var rl := car.get_node_or_null("WheelRL") as VehicleWheel3D
	var rr := car.get_node_or_null("WheelRR") as VehicleWheel3D
	_assert(fl != null and fr != null and rl != null and rr != null, "Missing VehicleWheel3D nodes")
	_assert(fl.use_as_steering and fr.use_as_steering and not fl.use_as_traction, "Front wheels must steer only")
	_assert(rl.use_as_traction and rr.use_as_traction and not rl.use_as_steering, "Rear wheels must have traction (RWD)")
	_assert(fl.get_node_or_null("Wheel_FL") != null and rr.get_node_or_null("Wheel_RR") != null, "Wheel meshes not attached to VehicleWheel3Ds")
	var sw := car.get_node_or_null("Model/Steering_Wheel")
	_assert(sw != null and sw is MeshInstance3D, "Steering_Wheel must be a MeshInstance3D")
	var glass := car.get_node_or_null("Model/Glass_Windows") as MeshInstance3D
	_assert(glass != null, "Glass_Windows missing")
	var glass_mat := glass.mesh.surface_get_material(0) as StandardMaterial3D
	_assert(glass_mat != null and glass_mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "Glass_Windows must be transparent")
	_assert(car.interior_camera != null and car.third_person_camera != null, "InteriorCamera or ThirdPersonCamera missing")
	_assert(car.driver_door_area != null, "DriverDoorArea missing")

	# 5. Station note interaction
	station_note.on_interact(player)
	_assert(QuestManager.is_note_open, "Station note did not open")
	_assert(hud.note_panel.visible, "HUD note_panel should be visible")
	_assert(QuestManager.read_notes.size() >= 1, "Read note not recorded")
	QuestManager.close_dialogue_or_note()
	_assert(not hud.note_panel.visible, "HUD note_panel should close")

	# 6. Elektrichka interaction
	train.on_interact(player)
	_assert(hud.notification_panel.visible, "Elektrichka interaction should show HUD notification")

	# 7. Courtyards zone trigger
	zone_courtyards._on_body_entered(player)
	_assert(QuestManager.current_zone_name == "Дворы и панельки", "Zone name should update to Courtyards")
	_assert(QuestManager.current_stage == QuestManager.QuestStage.COURTYARDS, "Stage should advance to COURTYARDS")

	# 8. Locked DK Door before getting pass
	dk_door.on_interact(player)
	_assert(not dk_door.b_is_open, "DK door should remain locked without Key_SelyatinoPass")

	# 9. Pickup Pass Card
	pass_pickup.on_interact(player)
	_assert(QuestManager.has_key_item("Key_SelyatinoPass"), "QuestManager should have Key_SelyatinoPass")
	_assert(player.inventory_component.has_item("Key_SelyatinoPass"), "Inventory should contain Key_SelyatinoPass")
	_assert(QuestManager.current_stage == QuestManager.QuestStage.DK_MECHTA, "Stage should advance to DK_MECHTA")

	# 10. VAZ-2107 driver-door proximity prompt, boarding, 1st-person/3rd-person camera toggle, physics driving, exit
	car._on_door_area_body_entered(player)
	_assert(player.nearby_vehicle == car, "Player approaching DriverDoorArea should register nearby_vehicle")
	_assert(hud.prompt_panel.visible and hud.prompt_label.text.contains("ВАЗ-2107"), "HUD [E] prompt should show at driver door")

	car.on_interact(player)
	_assert(player.is_driving and car.stored_driver == player, "Player should be driving VAZ-2107")
	_assert(car.left_headlight.visible and car.right_headlight.visible, "VAZ-2107 headlights should be ON")
	_assert(car.interior_camera.current and not car.third_person_camera.current, "InteriorCamera should be active by default")
	car._toggle_camera_mode()
	_assert(car.third_person_camera.current and not car.interior_camera.current, "ThirdPersonCamera should be active after [C]")
	car._toggle_camera_mode()
	_assert(car.interior_camera.current, "InteriorCamera should be active after second [C]")

	# Test real driving physics forward (-Z) and steering wheel rotation via Input actions
	var start_pos := car.global_position
	var sw_base_z := (sw as Node3D).rotation.z
	Input.action_press("move_forward")
	Input.action_press("move_left")
	for _j in range(45):
		await get_tree().physics_frame
	Input.action_release("move_forward")
	Input.action_release("move_left")
	_assert(car.global_position.z < start_pos.z - 0.5, "VAZ-2107 VehicleBody3D should drive forward toward -Z")
	_assert((sw as Node3D).rotation.z > sw_base_z + 0.1, "Steering_Wheel should rotate when steering left")
	# Test braking + brake light boost
	Input.action_press("move_backward")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_assert(car.brake > 10.0, "Brake force should engage when pressing S while moving forward")
	Input.action_release("move_backward")
	car.exit_vehicle()
	_assert(not player.is_driving and car.stored_driver == null, "Player should exit VAZ-2107")
	_assert(not car.left_headlight.visible, "VAZ-2107 headlights should turn OFF on exit")
	_assert(player.camera.current, "Player Camera3D should be current after exiting car")
	_assert(player.global_position.distance_to(car.global_position) < 3.0, "Player should exit next to driver door")

	# 11. Hospital & Mall zone triggers
	zone_hospital._on_body_entered(player)
	_assert(QuestManager.current_zone_name == "Селятинская РБ №5", "Hospital zone trigger should update zone name")
	zone_mall._on_body_entered(player)
	_assert(QuestManager.current_zone_name == "Торговый центр «Селятино»", "Mall zone trigger should update zone name")

	# 12. DK Door opens with Pass
	dk_door.on_interact(player)
	_assert(dk_door.b_is_open, "DK door should open with Key_SelyatinoPass")

	# 13. Petrovich dialogue branching -> grants Key_ForestGate & advances to FOREST_PARK
	petrovich.on_interact(player)
	_assert(QuestManager.is_dialogue_open(), "Petrovich dialogue should open")
	_assert(hud.dialogue_panel.visible, "HUD dialogue panel should be visible")
	QuestManager.select_dialogue_choice(0)
	_assert(QuestManager.is_dialogue_open(), "Dialogue should advance to Node 1")
	QuestManager.select_dialogue_choice(0)
	_assert(not QuestManager.is_dialogue_open(), "Dialogue should close after finishing")
	_assert(QuestManager.has_key_item("Key_ForestGate"), "Should receive Key_ForestGate from Petrovich")
	_assert(QuestManager.current_stage == QuestManager.QuestStage.FOREST_PARK, "Stage should advance to FOREST_PARK")

	# 14. Forest Gate & Bus Stop Finale
	forest_gate.on_interact(player)
	_assert(forest_gate.b_is_open, "ForestGate should open with Key_ForestGate")
	bus_stop.on_interact(player)
	_assert(QuestManager.current_stage == QuestManager.QuestStage.COMPLETED, "Stage should be COMPLETED at BusStopFinale")
	_assert(hud.objective_label.text.contains("История «Селятино» завершена"), "HUD objective should show completed")

	if _failed:
		world.queue_free()
		get_tree().quit(1)
		return
	print("[VERIFY PASS] All 36 FBX assets, VehicleBody3D physics, cameras, doors, Hospital RB5, Mall, and quest assertions passed!")
	world.queue_free()
	get_tree().quit(0)
