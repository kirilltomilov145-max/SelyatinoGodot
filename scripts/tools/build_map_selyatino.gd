extends Node

const OUTPUT_SCENE_PATH := "res://Map_Selyatino.tscn"

const MODEL_PATHS := {
	"SM_Station_Platform": "res://assets/models/Station/SM_Station_Platform.fbx",
	"SM_Station_Canopy": "res://assets/models/Station/SM_Station_Canopy.fbx",
	"SM_Station_Pavilion": "res://assets/models/Station/SM_Station_Pavilion.fbx",
	"SM_Station_Sign": "res://assets/models/Station/SM_Station_Sign.fbx",
	"SM_Station_Bench": "res://assets/models/Station/SM_Station_Bench.fbx",
	"SM_Trash_Bin": "res://assets/models/Station/SM_Trash_Bin.fbx",
	"SM_Railway_Track": "res://assets/models/Station/SM_Railway_Track.fbx",
	"SM_Pedestrian_Crossing": "res://assets/models/Station/SM_Pedestrian_Crossing.fbx",
	"SM_Elektrichka_Car": "res://assets/models/Station/SM_Elektrichka_Car.fbx",
	"SM_Panelka_5Floor": "res://assets/models/Courtyards/SM_Panelka_5Floor.fbx",
	"SM_Panelka_9Floor": "res://assets/models/Courtyards/SM_Panelka_9Floor.fbx",
	"SM_Brick_House_5Floor": "res://assets/models/Courtyards/SM_Brick_House_5Floor.fbx",
	"SM_Garage_Box": "res://assets/models/Courtyards/SM_Garage_Box.fbx",
	"SM_Playground_Swing": "res://assets/models/Courtyards/SM_Playground_Swing.fbx",
	"SM_Playground_Sandbox": "res://assets/models/Courtyards/SM_Playground_Sandbox.fbx",
	"SM_Playground_Slide": "res://assets/models/Courtyards/SM_Playground_Slide.fbx",
	"SM_Concrete_Fence": "res://assets/models/Courtyards/SM_Concrete_Fence.fbx",
	"SM_Street_Lamp": "res://assets/models/Courtyards/SM_Street_Lamp.fbx",
	"SM_VAZ_2107": "res://assets/models/Courtyards/SM_VAZ_2107.fbx",
	"SM_Pass_Card": "res://assets/models/Courtyards/SM_Pass_Card.fbx",
	"SM_Square_Plaza": "res://assets/models/DKMechta/SM_Square_Plaza.fbx",
	"SM_Square_Fountain": "res://assets/models/DKMechta/SM_Square_Fountain.fbx",
	"SM_DK_Mechta": "res://assets/models/DKMechta/SM_DK_Mechta.fbx",
	"SM_DK_Door": "res://assets/models/DKMechta/SM_DK_Door.fbx",
	"SM_NPC_Guard": "res://assets/models/DKMechta/SM_NPC_Guard.fbx",
	"SM_Hospital_RB5": "res://assets/models/DKMechta/SM_Hospital_RB5.fbx",
	"SM_Shopping_Center": "res://assets/models/DKMechta/SM_Shopping_Center.fbx",
	"SM_Kiosk_Pavilion": "res://assets/models/DKMechta/SM_Kiosk_Pavilion.fbx",
	"SM_Bench_Park": "res://assets/models/DKMechta/SM_Bench_Park.fbx",
	"SM_Forest_Gazebo": "res://assets/models/ForestPark/SM_Forest_Gazebo.fbx",
	"SM_Pine_Tree_A": "res://assets/models/ForestPark/SM_Pine_Tree_A.fbx",
	"SM_Pine_Tree_B": "res://assets/models/ForestPark/SM_Pine_Tree_B.fbx",
	"SM_Birch_Tree": "res://assets/models/ForestPark/SM_Birch_Tree.fbx",
	"SM_Highway_Kyivskoye": "res://assets/models/ForestPark/SM_Highway_Kyivskoye.fbx",
	"SM_Bus_Stop_Pavilion": "res://assets/models/ForestPark/SM_Bus_Stop_Pavilion.fbx",
	"SM_Road_Sign": "res://assets/models/ForestPark/SM_Road_Sign.fbx",
}

var _mat_grass: StandardMaterial3D
var _mat_asphalt: StandardMaterial3D
var _mat_sidewalk: StandardMaterial3D
var _mat_curb: StandardMaterial3D
var _mat_marking: StandardMaterial3D
var _mat_trail: StandardMaterial3D
var _trimesh_cache: Dictionary = {}


func _ready() -> void:
	_init_world_materials()

	var root := Node3D.new()
	root.name = "Map_Selyatino"

	_build_environment(root)
	_build_ground_and_road_network(root)
	_build_station_zone(root)
	_build_residential_quarters(root)
	_build_town_landmarks_and_dk(root)
	_build_forest_park_and_highway(root)
	_build_lamps(root)
	_build_gameplay_actors(root)
	_build_zone_triggers(root)

	var player_ps: PackedScene = load("res://scenes/player/player.tscn")
	var player := player_ps.instantiate()
	player.name = "Player"
	player.position = Vector3(-12.0, 1.25, 1.0)
	player.rotation_degrees = Vector3(0.0, -70.0, 0.0)
	root.add_child(player)
	player.owner = root

	var hud_ps: PackedScene = load("res://scenes/ui/hud.tscn")
	var hud := hud_ps.instantiate()
	hud.name = "HUD"
	root.add_child(hud)
	hud.owner = root

	var director := Node.new()
	director.name = "StoryDirector"
	director.set_script(load("res://scripts/world/selyatino_story_director.gd"))
	root.add_child(director)
	director.owner = root

	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		printerr("[BuildMap] Failed to pack Map_Selyatino.tscn: ", err)
		get_tree().quit(1)
		return

	err = ResourceSaver.save(packed, OUTPUT_SCENE_PATH)
	if err != OK:
		printerr("[BuildMap] Failed to save Map_Selyatino.tscn: ", err)
		get_tree().quit(1)
		return

	print("[BuildMap] Successfully built and saved ", OUTPUT_SCENE_PATH)
	root.free()
	get_tree().quit(0)


func _init_world_materials() -> void:
	_mat_grass = SelyatinoMaterialHelper.make_world_pbr_material("Mat_Ground_Forest", 0.22, true, Color(0.85, 0.92, 0.80))
	_mat_asphalt = SelyatinoMaterialHelper.make_world_pbr_material("Mat_Asphalt_Wet", 0.28, true, Color.WHITE)
	_mat_sidewalk = SelyatinoMaterialHelper.make_world_pbr_material("Mat_Concrete_Platform", 0.35, true, Color(0.95, 0.95, 0.95))
	_mat_curb = SelyatinoMaterialHelper.make_world_pbr_material("Mat_Concrete_Dark", 0.45, true, Color.WHITE)
	_mat_marking = SelyatinoMaterialHelper.make_world_pbr_material("Mat_Road_Marking", 0.50, true, Color.WHITE)
	_mat_trail = SelyatinoMaterialHelper.make_world_pbr_material("Mat_Wood_Dark", 0.35, true, Color(0.88, 0.78, 0.65))


func _build_environment(root: Node3D) -> void:
	var env_node := WorldEnvironment.new()
	env_node.name = "WorldEnvironment"

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.06, 0.10, 0.20)
	sky_mat.sky_horizon_color = Color(0.24, 0.30, 0.42)
	sky_mat.ground_bottom_color = Color(0.07, 0.08, 0.10)
	sky_mat.ground_horizon_color = Color(0.18, 0.22, 0.30)
	sky_mat.sun_angle_max = 12.0
	sky.sky_material = sky_mat
	env.sky = sky

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color(0.24, 0.30, 0.42)
	env.fog_light_energy = 0.65
	env.fog_density = 0.0055
	env.glow_enabled = true
	env.glow_intensity = 0.45

	env_node.environment = env
	root.add_child(env_node)
	env_node.owner = root

	var moon := DirectionalLight3D.new()
	moon.name = "EveningSkyLight"
	moon.rotation_degrees = Vector3(-32.0, -35.0, 0.0)
	moon.light_color = Color(0.78, 0.85, 1.0)
	moon.light_energy = 1.05
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 160.0
	root.add_child(moon)
	moon.owner = root


func _build_ground_and_road_network(root: Node3D) -> void:
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	root.add_child(terrain)
	terrain.owner = root

	# Main ground slab (320m x 310m)
	_add_box_collider_mesh(
		terrain, root, "Ground_Selyatino",
		Vector3(0.0, -0.25, -95.0), Vector3(320.0, 0.5, 310.0), _mat_grass
	)

	# --- Connected Asphalt Road Network with clean curb gaps at EVERY intersection & driveway! ---
	# 1. Ul. Vokzalnaya (Z = -20.0, X: -105..+105)
	_add_road_with_gaps(
		terrain, root, "Road_Vokzalnaya",
		Vector3(0.0, 0.0, -20.0), 210.0, 9.0, false,
		[[-67.5, -56.5], [-5.2, 5.2], [56.5, 67.5]],
		[[-67.5, -56.5], [-5.2, 5.2], [56.5, 67.5]]
	)

	# 2. Ul. Yuzhnaya (Z = -74.0, X: -105..+105)
	_add_road_with_gaps(
		terrain, root, "Road_Yuzhnaya",
		Vector3(0.0, 0.0, -74.0), 210.0, 9.0, false,
		[[-67.5, -56.5], [-5.2, 5.2], [56.5, 67.5]],
		[[-67.5, -56.5], [-5.2, 5.2], [56.5, 67.5]]
	)

	# 3. Ul. Lesoparkovaya (Z = -146.0, X: -105..+105)
	_add_road_with_gaps(
		terrain, root, "Road_Lesoparkovaya",
		Vector3(0.0, 0.0, -146.0), 210.0, 9.0, false,
		[[-67.5, -56.5], [17.0, 23.5], [56.5, 67.5]],
		[[-67.5, -56.5], [56.5, 67.5]]
	)

	# 4. Prishosseynaya Service Road along Kyivskoye Hwy (Z = -180.0, X: -72..+72)
	_add_road_with_gaps(
		terrain, root, "Road_Prishosseynaya",
		Vector3(0.0, 0.0, -180.0), 144.0, 8.6, false,
		[[-67.5, -56.5], [-2.5, 9.0], [56.5, 67.5]],
		[[-67.5, -56.5], [56.5, 67.5]]
	)

	# Paved apron for VAZ-2107 (connected seamlessly to Road_StationToDK at X=0, Z=-47.5)
	_add_road_with_gaps(
		terrain, root, "Road_StationToDK",
		Vector3(0.0, 0.0, -48.0), 68.0, 8.6, true,
		[[-25.5, -14.5], [-79.5, -68.5]],
		[[-53.5, -42.5]]  # East curb opens into VAZ-2107 Courtyard Apron!
	)

	# 6. Ul. Bolnichnaya (West Ave: X = -62.0, Z: -16..-184, center Z = -100, len = 168)
	_add_road_with_gaps(
		terrain, root, "Road_Bolnichnaya",
		Vector3(-62.0, 0.0, -100.0), 168.0, 9.0, true,
		[[-132.0, -84.0], [-184.5, -175.0], [-151.5, -140.5], [-100.5, -91.5], [-79.5, -68.5], [-25.5, -15.5]],
		[[-184.5, -175.0], [-151.5, -140.5], [-100.5, -91.5], [-79.5, -68.5], [-25.5, -15.5]]
	)

	# 7. Ul. Sportivnaya (East Ave: X = +62.0, Z: -16..-184, center Z = -100, len = 168)
	_add_road_with_gaps(
		terrain, root, "Road_Sportivnaya",
		Vector3(62.0, 0.0, -100.0), 168.0, 9.0, true,
		[[-184.5, -175.0], [-151.5, -140.5], [-100.5, -91.5], [-79.5, -68.5], [-25.5, -15.5]],
		[[-132.0, -84.0], [-184.5, -175.0], [-151.5, -140.5], [-100.5, -91.5], [-79.5, -68.5], [-25.5, -15.5]]
	)

	# 8. Plaza Side Streets connecting West/East avenues to DK Square (Z = -96)
	_add_box_collider_mesh(terrain, root, "Road_PlazaWestBranch", Vector3(-39.0, 0.02, -96.0), Vector3(38.0, 0.04, 7.2), _mat_asphalt)
	_add_box_collider_mesh(terrain, root, "Road_PlazaEastBranch", Vector3(39.0, 0.02, -96.0), Vector3(38.0, 0.04, 7.2), _mat_asphalt)

	# 9. Paved Forecourt Parking Lots:
	_add_box_collider_mesh(terrain, root, "Station_NorthApron", Vector3(0.0, 0.015, -14.0), Vector3(44.0, 0.03, 5.2), _mat_sidewalk)
	_add_box_collider_mesh(terrain, root, "Station_SouthForecourt", Vector3(0.0, 0.015, 11.0), Vector3(56.0, 0.03, 12.0), _mat_asphalt)

	# Hospital RB №5 Forecourt & Ambulance Parking (X = -82 .. -67, Z = -132 .. -84)
	_add_parking_lot(terrain, root, "Parking_Hospital_RB5", Vector3(-74.0, 0.0, -108.0), 15.0, 46.0, true)

	# Shopping Center Parking Lot (X = +67 .. +82, Z = -132 .. -84)
	_add_parking_lot(terrain, root, "Parking_ShoppingCenter", Vector3(74.0, 0.0, -108.0), 15.0, 44.0, false)

	# VAZ-2107 Courtyard Parking Apron (connected seamlessly to Road_StationToDK at X=0, Z=-47.5)
	_add_box_collider_mesh(terrain, root, "Courtyard_CarApron", Vector3(11.5, 0.018, -47.5), Vector3(15.0, 0.036, 9.5), _mat_asphalt)

	# 10. Crosswalks at key intersections
	for cw_pos in [
		Vector3(0.0, 0.044, -18.5),
		Vector3(0.0, 0.044, -70.0),
		Vector3(-62.0, 0.044, -74.0),
		Vector3(62.0, 0.044, -74.0),
		Vector3(20.0, 0.044, -146.0),
	]:
		_add_crosswalk(terrain, root, cw_pos)

	# 11. Pedestrian walkways & Ramps
	var ramp := _add_box_collider_mesh(
		terrain, root, "Station_Crossing_Ramp",
		Vector3(0.0, 0.64, -3.45), Vector3(3.4, 0.18, 1.9), _mat_sidewalk
	)
	ramp.rotation_degrees = Vector3(-30.0, 0.0, 0.0)

	var north_exit := _add_box_collider_mesh(
		terrain, root, "Station_NorthExitSlope",
		Vector3(0.0, 0.10, -10.8), Vector3(3.8, 0.12, 2.8), _mat_sidewalk
	)
	north_exit.rotation_degrees = Vector3(5.0, 0.0, 0.0)

	var dk_ramp_body := StaticBody3D.new()
	dk_ramp_body.name = "DK_Stairs_RampCollision"
	dk_ramp_body.position = Vector3(0.0, 0.42, -105.8)
	dk_ramp_body.rotation_degrees = Vector3(20.0, 0.0, 0.0)
	terrain.add_child(dk_ramp_body)
	dk_ramp_body.owner = root
	var dk_ramp_col := CollisionShape3D.new()
	var dk_ramp_shape := BoxShape3D.new()
	dk_ramp_shape.size = Vector3(16.0, 0.25, 2.8)
	dk_ramp_col.shape = dk_ramp_shape
	dk_ramp_body.add_child(dk_ramp_col)
	dk_ramp_col.owner = root

	_add_box_collider_mesh(terrain, root, "Path_DK_To_Gate", Vector3(20.5, 0.015, -118.0), Vector3(3.4, 0.03, 34.0), _mat_sidewalk)
	_add_box_collider_mesh(terrain, root, "Path_Gate_To_Forest", Vector3(10.0, 0.015, -139.0), Vector3(24.0, 0.03, 3.6), _mat_trail)
	_add_box_collider_mesh(terrain, root, "Path_Forest_Trail", Vector3(0.0, 0.015, -167.0), Vector3(3.8, 0.03, 44.0), _mat_trail)


func _compute_spans(start_val: float, end_val: float, gaps: Array) -> Array:
	var spans := [[start_val, end_val]]
	for g in gaps:
		var g0: float = float(g[0])
		var g1: float = float(g[1])
		var next_spans: Array = []
		for s in spans:
			var a: float = s[0]
			var b: float = s[1]
			if g1 <= a or g0 >= b:
				next_spans.append([a, b])
			else:
				if g0 > a + 0.3:
					next_spans.append([a, g0])
				if g1 < b - 0.3:
					next_spans.append([g1, b])
		spans = next_spans
	return spans


func _add_road_with_gaps(
	parent: Node3D,
	root: Node3D,
	road_name: String,
	center: Vector3,
	length: float,
	width: float,
	north_south: bool,
	gaps_side_neg: Array,
	gaps_side_pos: Array
) -> void:
	var road_grp := Node3D.new()
	road_grp.name = road_name
	road_grp.position = center
	parent.add_child(road_grp)
	road_grp.owner = root

	var size_vec := Vector3(width, 0.04, length) if north_south else Vector3(length, 0.04, width)
	_add_box_collider_mesh(road_grp, root, "Asphalt", Vector3(0.0, 0.02, 0.0), size_vec, _mat_asphalt)

	var axis_center := center.z if north_south else center.x
	var start_val := axis_center - length * 0.5
	var end_val := axis_center + length * 0.5
	var sw_w := 2.4
	var curb_w := 0.26

	for side_idx in range(2):
		var side := -1.0 if side_idx == 0 else 1.0
		var gaps: Array = gaps_side_neg if side_idx == 0 else gaps_side_pos
		var spans := _compute_spans(start_val, end_val, gaps)
		var curb_off := side * (width * 0.5 + curb_w * 0.5)
		var sw_off := side * (width * 0.5 + curb_w + sw_w * 0.5)

		for si in range(spans.size()):
			var a: float = spans[si][0]
			var b: float = spans[si][1]
			var seg_len := b - a
			var seg_mid := (a + b) * 0.5 - axis_center

			var curb_pos := Vector3(curb_off, 0.08, seg_mid) if north_south else Vector3(seg_mid, 0.08, curb_off)
			var curb_sz := Vector3(curb_w, 0.16, seg_len) if north_south else Vector3(seg_len, 0.16, curb_w)
			_add_box_collider_mesh(road_grp, root, "Curb_%s_%d" % ["N" if side < 0 else "P", si], curb_pos, curb_sz, _mat_curb)

			var sw_pos := Vector3(sw_off, 0.06, seg_mid) if north_south else Vector3(seg_mid, 0.06, sw_off)
			var sw_sz := Vector3(sw_w, 0.12, seg_len) if north_south else Vector3(seg_len, 0.12, sw_w)
			_add_box_collider_mesh(road_grp, root, "Sidewalk_%s_%d" % ["N" if side < 0 else "P", si], sw_pos, sw_sz, _mat_sidewalk)

	var all_gaps := gaps_side_neg + gaps_side_pos
	var step := 6.0
	var count := int(length / step)
	for i in range(count):
		var d := -length * 0.5 + step * 0.5 + i * step
		var world_coord := axis_center + d
		var skip_dash := false
		for g in all_gaps:
			if world_coord >= float(g[0]) and world_coord <= float(g[1]):
				skip_dash = true
				break
		if skip_dash:
			continue
		var m_pos := Vector3(0.0, 0.042, d) if north_south else Vector3(d, 0.042, 0.0)
		var m_sz := Vector3(0.14, 0.008, 2.8) if north_south else Vector3(2.8, 0.008, 0.14)
		_add_visual_box(road_grp, root, "Dash_%d" % i, m_pos, m_sz, _mat_marking)


func _add_parking_lot(parent: Node3D, root: Node3D, lot_name: String, center: Vector3, w_x: float, l_z: float, stalls_west: bool) -> void:
	var grp := Node3D.new()
	grp.name = lot_name
	grp.position = center
	parent.add_child(grp)
	grp.owner = root

	_add_box_collider_mesh(grp, root, "LotPad", Vector3(0.0, 0.018, 0.0), Vector3(w_x, 0.036, l_z), _mat_asphalt)
	var line_x := -w_x * 0.25 if stalls_west else w_x * 0.25
	var n_stalls := int(l_z / 3.4)
	for i in range(n_stalls):
		var sz := -l_z * 0.44 + i * 3.4
		_add_visual_box(grp, root, "StallLine_%d" % i, Vector3(line_x, 0.040, sz), Vector3(4.6, 0.008, 0.12), _mat_marking)


func _add_crosswalk(parent: Node3D, root: Node3D, pos: Vector3) -> void:
	var grp := Node3D.new()
	grp.name = "Crosswalk_%d_%d" % [int(pos.x), int(-pos.z)]
	grp.position = pos
	parent.add_child(grp)
	grp.owner = root
	for i in range(-3, 4):
		_add_visual_box(grp, root, "Stripe_%d" % (i + 3), Vector3(float(i) * 0.9, 0.004, 0.0), Vector3(0.45, 0.008, 3.0), _mat_marking)


func _build_station_zone(root: Node3D) -> void:
	var st := Node3D.new()
	st.name = "Zone_Station"
	root.add_child(st)
	st.owner = root

	_spawn_fbx_prop(st, root, "Platform_Main", "SM_Station_Platform", Vector3(0.0, 0.0, 0.0), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "Canopy_Main", "SM_Station_Canopy", Vector3(-2.0, 1.15, 0.0), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "Pavilion_Tickets", "SM_Station_Pavilion", Vector3(16.0, 1.15, 4.5), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "StationSign_South", "SM_Station_Sign", Vector3(-16.0, 1.15, 1.8), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "StationBench_0", "SM_Station_Bench", Vector3(-6.0, 1.17, 1.2), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "StationBench_1", "SM_Station_Bench", Vector3(4.0, 1.17, 1.2), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "StationTrashBin_0", "SM_Trash_Bin", Vector3(-4.2, 1.17, 1.2), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "StationTrashBin_1", "SM_Trash_Bin", Vector3(6.2, 1.17, 1.2), Vector3.ZERO, true)

	_spawn_fbx_prop(st, root, "Platform_North", "SM_Station_Platform", Vector3(-36.0, 0.0, -13.8), Vector3(0.0, 180.0, 0.0), true)
	_spawn_fbx_prop(st, root, "StationSign_North", "SM_Station_Sign", Vector3(-24.0, 1.15, -13.8), Vector3(0.0, 180.0, 0.0), true)

	for x_pos in [-60.0, -36.0, -12.0, 12.0, 36.0, 60.0]:
		for z_pos in [-4.4, -9.2]:
			_spawn_fbx_prop(st, root, "Track_%d_%d" % [int(x_pos), int(-z_pos * 10)], "SM_Railway_Track", Vector3(x_pos, 0.0, z_pos), Vector3.ZERO, true)

	_spawn_fbx_prop(st, root, "PedestrianCrossing", "SM_Pedestrian_Crossing", Vector3(0.0, 0.0, -6.8), Vector3.ZERO, true)

	_spawn_fbx_prop(st, root, "Station_Kiosk_W", "SM_Kiosk_Pavilion", Vector3(-11.0, 0.0, 11.5), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "Station_Kiosk_E", "SM_Kiosk_Pavilion", Vector3(9.0, 0.0, 11.5), Vector3.ZERO, true)
	_spawn_fbx_prop(st, root, "Station_BusStop", "SM_Bus_Stop_Pavilion", Vector3(24.0, 0.0, -13.5), Vector3(0.0, 180.0, 0.0), true)

	for fx in range(-84, -30, 4):
		_spawn_fbx_prop(st, root, "RailFence_W_%d" % (-fx), "SM_Concrete_Fence", Vector3(float(fx), 0.0, -12.0), Vector3.ZERO, true)
	for fx in range(34, 88, 4):
		_spawn_fbx_prop(st, root, "RailFence_E_%d" % fx, "SM_Concrete_Fence", Vector3(float(fx), 0.0, -12.0), Vector3.ZERO, true)

	_spawn_fbx_prop(st, root, "SouthBackdrop_House_W", "SM_Brick_House_5Floor", Vector3(-34.0, 0.0, 28.0), Vector3(0.0, 180.0, 0.0), true)
	_spawn_fbx_prop(st, root, "SouthBackdrop_House_E", "SM_Panelka_5Floor", Vector3(32.0, 0.0, 28.0), Vector3(0.0, 180.0, 0.0), true)


func _build_residential_quarters(root: Node3D) -> void:
	var cy := Node3D.new()
	cy.name = "Zone_Courtyards"
	root.add_child(cy)
	cy.owner = root

	# Block Center-West (X: -54..-8, Z: -28..-66)
	_spawn_fbx_prop(cy, root, "Panelka5_CW_South", "SM_Panelka_5Floor", Vector3(-31.0, 0.0, -37.0), Vector3.ZERO, true)
	for gi in range(5):
		_spawn_fbx_prop(cy, root, "Garage_CW_%d" % gi, "SM_Garage_Box", Vector3(-28.0 + gi * 4.2, 0.0, -61.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "Swing_CW", "SM_Playground_Swing", Vector3(-25.0, 0.0, -50.0), Vector3(0.0, 15.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Sandbox_CW", "SM_Playground_Sandbox", Vector3(-19.0, 0.0, -49.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "Slide_CW", "SM_Playground_Slide", Vector3(-32.0, 0.0, -50.0), Vector3(0.0, 90.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Bench_CW_0", "SM_Bench_Park", Vector3(-22.0, 0.0, -45.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "Bench_CW_1", "SM_Bench_Park", Vector3(-15.0, 0.0, -53.5), Vector3(0.0, 180.0, 0.0), true)

	# Block Center-East (X: +8..+54, Z: -28..-66)
	_spawn_fbx_prop(cy, root, "BrickHouse5_CE_South", "SM_Brick_House_5Floor", Vector3(31.0, 0.0, -37.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "Panelka5_CE_North", "SM_Panelka_5Floor", Vector3(32.0, 0.0, -58.0), Vector3(0.0, 180.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Swing_CE", "SM_Playground_Swing", Vector3(28.0, 0.0, -48.0), Vector3(0.0, -20.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Sandbox_CE", "SM_Playground_Sandbox", Vector3(35.0, 0.0, -48.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "Bench_CE_0", "SM_Bench_Park", Vector3(24.0, 0.0, -44.0), Vector3.ZERO, true)

	# Far-West Residential Block (X: -120..-70, Z: -28..-66)
	_spawn_fbx_prop(cy, root, "Panelka9_FW_South", "SM_Panelka_9Floor", Vector3(-92.0, 0.0, -37.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "BrickHouse5_FW_North", "SM_Brick_House_5Floor", Vector3(-92.0, 0.0, -58.0), Vector3(0.0, 180.0, 0.0), true)
	for gi in range(4):
		_spawn_fbx_prop(cy, root, "Garage_FW_%d" % gi, "SM_Garage_Box", Vector3(-116.0, 0.0, -41.0 - gi * 4.5), Vector3(0.0, 90.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Slide_FW", "SM_Playground_Slide", Vector3(-88.0, 0.0, -48.0), Vector3(0.0, 180.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Sandbox_FW", "SM_Playground_Sandbox", Vector3(-96.0, 0.0, -48.0), Vector3.ZERO, true)

	# Far-East Residential Block (X: +70..+120, Z: -28..-66)
	_spawn_fbx_prop(cy, root, "Panelka9_FE_South", "SM_Panelka_9Floor", Vector3(92.0, 0.0, -37.0), Vector3.ZERO, true)
	_spawn_fbx_prop(cy, root, "Panelka5_FE_North", "SM_Panelka_5Floor", Vector3(92.0, 0.0, -58.0), Vector3(0.0, 180.0, 0.0), true)
	for gi in range(4):
		_spawn_fbx_prop(cy, root, "Garage_FE_%d" % gi, "SM_Garage_Box", Vector3(117.0, 0.0, -41.0 - gi * 4.5), Vector3(0.0, -90.0, 0.0), true)
	_spawn_fbx_prop(cy, root, "Swing_FE", "SM_Playground_Swing", Vector3(90.0, 0.0, -48.0), Vector3(0.0, 30.0, 0.0), true)


func _build_town_landmarks_and_dk(root: Node3D) -> void:
	var dk := Node3D.new()
	dk.name = "Zone_DKMechta"
	root.add_child(dk)
	dk.owner = root

	_spawn_fbx_prop(dk, root, "Square_Plaza", "SM_Square_Plaza", Vector3(0.0, 0.0, -96.0), Vector3.ZERO, true)
	_spawn_fbx_prop(dk, root, "Square_Fountain", "SM_Square_Fountain", Vector3(0.0, 0.1, -92.0), Vector3.ZERO, true)
	_spawn_fbx_prop(dk, root, "DK_Mechta", "SM_DK_Mechta", Vector3(0.0, 0.0, -118.0), Vector3.ZERO, true)
	for side_x in [-16.0, 16.0]:
		_spawn_fbx_prop(dk, root, "PlazaBench_%s_1" % ("W" if side_x < 0 else "E"), "SM_Bench_Park", Vector3(side_x, 0.1, -90.0), Vector3(0.0, 90.0 if side_x < 0 else -90.0, 0.0), true)
		_spawn_fbx_prop(dk, root, "PlazaBench_%s_2" % ("W" if side_x < 0 else "E"), "SM_Bench_Park", Vector3(side_x, 0.1, -98.0), Vector3(0.0, 90.0 if side_x < 0 else -90.0, 0.0), true)

	_spawn_fbx_prop(dk, root, "Panelka9_Plaza_W", "SM_Panelka_9Floor", Vector3(-39.0, 0.0, -119.5), Vector3(0.0, 90.0, 0.0), true)
	_spawn_fbx_prop(dk, root, "Panelka9_Plaza_E", "SM_Panelka_9Floor", Vector3(39.0, 0.0, -119.5), Vector3(0.0, -90.0, 0.0), true)

	# Селятинская районная больница №5 (РБ №5)
	_spawn_fbx_prop(dk, root, "Hospital_RB5", "SM_Hospital_RB5", Vector3(-96.0, 0.0, -108.0), Vector3(0.0, 90.0, 0.0), true)
	_spawn_fbx_prop(dk, root, "Hospital_Bench_0", "SM_Bench_Park", Vector3(-78.0, 0.0, -92.0), Vector3(0.0, 90.0, 0.0), true)
	_spawn_fbx_prop(dk, root, "Hospital_Bench_1", "SM_Bench_Park", Vector3(-78.0, 0.0, -124.0), Vector3(0.0, 90.0, 0.0), true)
	for fx in range(-116, -68, 4):
		_spawn_fbx_prop(dk, root, "HospFence_S_%d" % (-fx), "SM_Concrete_Fence", Vector3(float(fx), 0.0, -82.0), Vector3.ZERO, true)
		_spawn_fbx_prop(dk, root, "HospFence_N_%d" % (-fx), "SM_Concrete_Fence", Vector3(float(fx), 0.0, -135.0), Vector3.ZERO, true)
	for fz in range(-132, -84, 4):
		_spawn_fbx_prop(dk, root, "HospFence_W_%d" % (-fz), "SM_Concrete_Fence", Vector3(-118.0, 0.0, float(fz)), Vector3(0.0, 90.0, 0.0), true)

	# Торговый центр «Селятино» (ТЦ)
	_spawn_fbx_prop(dk, root, "ShoppingCenter_Selyatino", "SM_Shopping_Center", Vector3(94.0, 0.0, -108.0), Vector3(0.0, -90.0, 0.0), true)
	_spawn_fbx_prop(dk, root, "Mall_Kiosk", "SM_Kiosk_Pavilion", Vector3(74.0, 0.0, -86.0), Vector3(0.0, -90.0, 0.0), true)
	_spawn_fbx_prop(dk, root, "Mall_Bench_0", "SM_Bench_Park", Vector3(81.0, 0.0, -96.0), Vector3(0.0, -90.0, 0.0), true)
	_spawn_fbx_prop(dk, root, "Mall_Bench_1", "SM_Bench_Park", Vector3(81.0, 0.0, -120.0), Vector3(0.0, -90.0, 0.0), true)

	for fx in range(-24, 18, 4):
		_spawn_fbx_prop(dk, root, "ParkFence_W_%d" % (fx + 30), "SM_Concrete_Fence", Vector3(float(fx), 0.0, -132.0), Vector3.ZERO, true)
	for fx in range(24, 30, 4):
		_spawn_fbx_prop(dk, root, "ParkFence_E_%d" % fx, "SM_Concrete_Fence", Vector3(float(fx), 0.0, -132.0), Vector3.ZERO, true)


func _build_forest_park_and_highway(root: Node3D) -> void:
	var fp := Node3D.new()
	fp.name = "Zone_ForestPark"
	root.add_child(fp)
	fp.owner = root

	_spawn_fbx_prop(fp, root, "Forest_Gazebo", "SM_Forest_Gazebo", Vector3(-8.0, 0.0, -162.0), Vector3(0.0, -25.0, 0.0), true)

	for hx in [-120.0, -80.0, -40.0, 0.0, 40.0, 80.0, 120.0]:
		_spawn_fbx_prop(fp, root, "Highway_Kyivskoye_%d" % int(hx), "SM_Highway_Kyivskoye", Vector3(hx, 0.0, -196.0), Vector3.ZERO, true)

	_spawn_fbx_prop(fp, root, "BusStop_Pavilion", "SM_Bus_Stop_Pavilion", Vector3(4.0, 0.0, -186.0), Vector3.ZERO, true)
	_spawn_fbx_prop(fp, root, "Highway_Kiosk", "SM_Kiosk_Pavilion", Vector3(-5.0, 0.0, -185.5), Vector3.ZERO, true)
	_spawn_fbx_prop(fp, root, "TownSign_West", "SM_Road_Sign", Vector3(-53.0, 0.0, -185.0), Vector3.ZERO, true)
	_spawn_fbx_prop(fp, root, "TownSign_East", "SM_Road_Sign", Vector3(53.0, 0.0, -185.0), Vector3.ZERO, true)

	_spawn_fbx_prop(fp, root, "BrickHouse5_NorthWest", "SM_Brick_House_5Floor", Vector3(-92.0, 0.0, -164.0), Vector3.ZERO, true)
	_spawn_fbx_prop(fp, root, "Panelka5_NorthEast", "SM_Panelka_5Floor", Vector3(92.0, 0.0, -164.0), Vector3.ZERO, true)

	var park_trees := [
		["SM_Pine_Tree_A", Vector3(-16.0, 0.0, -154.0), 12.0, 1.15],
		["SM_Pine_Tree_B", Vector3(-24.0, 0.0, -158.0), 45.0, 1.0],
		["SM_Birch_Tree", Vector3(-18.0, 0.0, -167.0), 80.0, 1.1],
		["SM_Pine_Tree_A", Vector3(-30.0, 0.0, -168.0), 110.0, 1.2],
		["SM_Birch_Tree", Vector3(-15.0, 0.0, -173.0), 30.0, 0.95],
		["SM_Pine_Tree_B", Vector3(-26.0, 0.0, -173.0), 195.0, 1.15],
		["SM_Pine_Tree_A", Vector3(-42.0, 0.0, -156.0), 65.0, 1.25],
		["SM_Birch_Tree", Vector3(-46.0, 0.0, -166.0), 15.0, 1.05],
		["SM_Pine_Tree_B", Vector3(-38.0, 0.0, -173.0), 95.0, 1.1],
		["SM_Pine_Tree_A", Vector3(-50.0, 0.0, -173.0), 210.0, 1.0],
		["SM_Pine_Tree_B", Vector3(10.0, 0.0, -155.0), 40.0, 1.1],
		["SM_Birch_Tree", Vector3(16.0, 0.0, -162.0), 140.0, 1.05],
		["SM_Pine_Tree_A", Vector3(24.0, 0.0, -156.0), 75.0, 1.2],
		["SM_Pine_Tree_B", Vector3(32.0, 0.0, -166.0), 20.0, 1.0],
		["SM_Birch_Tree", Vector3(12.0, 0.0, -173.0), 160.0, 1.15],
		["SM_Pine_Tree_A", Vector3(22.0, 0.0, -173.0), 240.0, 1.1],
		["SM_Pine_Tree_B", Vector3(44.0, 0.0, -158.0), 50.0, 1.25],
		["SM_Birch_Tree", Vector3(48.0, 0.0, -170.0), 120.0, 1.0],
		["SM_Pine_Tree_A", Vector3(38.0, 0.0, -173.0), 185.0, 1.15],
		["SM_Birch_Tree", Vector3(-7.0, 0.0, -173.0), 88.0, 1.0],
	]

	for x in range(-132, 136, 14):
		var tree_type := "SM_Pine_Tree_A" if (abs(x) % 28 == 0) else ("SM_Birch_Tree" if (abs(x) % 21 == 0) else "SM_Pine_Tree_B")
		park_trees.append([tree_type, Vector3(float(x), 0.0, -214.0), float((abs(x) * 17) % 360), 1.15])
		park_trees.append(["SM_Pine_Tree_A" if tree_type != "SM_Pine_Tree_A" else "SM_Birch_Tree", Vector3(float(x + 6), 0.0, -225.0), float((abs(x) * 29) % 360), 1.25])

	for z in range(-180, 32, 16):
		park_trees.append(["SM_Pine_Tree_A", Vector3(-130.0, 0.0, float(z)), float(abs(z) * 19 % 360), 1.2])
		park_trees.append(["SM_Birch_Tree", Vector3(-122.0, 0.0, float(z + 7)), float(abs(z) * 23 % 360), 1.05])
		park_trees.append(["SM_Pine_Tree_B", Vector3(130.0, 0.0, float(z)), float(abs(z) * 31 % 360), 1.2])
		park_trees.append(["SM_Birch_Tree", Vector3(122.0, 0.0, float(z + 7)), float(abs(z) * 13 % 360), 1.05])

	for pt in [
		["SM_Birch_Tree", Vector3(-12.0, 0.0, -40.0), 25.0, 0.95],
		["SM_Birch_Tree", Vector3(14.0, 0.0, -40.0), 70.0, 0.95],
		["SM_Pine_Tree_B", Vector3(-44.0, 0.0, -48.0), 110.0, 1.0],
		["SM_Birch_Tree", Vector3(48.0, 0.0, -48.0), 145.0, 0.95],
		["SM_Birch_Tree", Vector3(-24.0, 0.0, -86.0), 40.0, 1.0],
		["SM_Birch_Tree", Vector3(24.0, 0.0, -86.0), 85.0, 1.0],
		["SM_Pine_Tree_A", Vector3(-25.0, 0.0, -112.0), 15.0, 1.1],
		["SM_Pine_Tree_A", Vector3(25.0, 0.0, -112.0), 55.0, 1.1],
		["SM_Birch_Tree", Vector3(-72.0, 0.0, -84.0), 95.0, 0.95],
		["SM_Birch_Tree", Vector3(-72.0, 0.0, -132.0), 155.0, 0.95],
		["SM_Birch_Tree", Vector3(72.0, 0.0, -84.0), 210.0, 0.95],
		["SM_Birch_Tree", Vector3(72.0, 0.0, -132.0), 260.0, 0.95],
		["SM_Pine_Tree_A", Vector3(-60.0, 0.0, 26.0), 30.0, 1.15],
		["SM_Birch_Tree", Vector3(0.0, 0.0, 26.0), 120.0, 1.05],
		["SM_Pine_Tree_B", Vector3(60.0, 0.0, 26.0), 200.0, 1.15],
	]:
		park_trees.append(pt)

	for idx in range(park_trees.size()):
		var t: Array = park_trees[idx]
		var tree_node := _spawn_fbx_prop(fp, root, "Tree_%d" % idx, t[0], t[1], Vector3(0.0, t[2], 0.0), true)
		if tree_node:
			var s: float = t[3]
			tree_node.scale = Vector3(s, s, s)


func _build_lamps(root: Node3D) -> void:
	var lamps_container := Node3D.new()
	lamps_container.name = "StreetLamps"
	root.add_child(lamps_container)
	lamps_container.owner = root

	var lamp_ps: PackedScene = load("res://scenes/world/street_lamp.tscn")
	var lamp_configs := [
		[Vector3(-6.2, 0.0, -24.0), -90.0, false],
		[Vector3(6.2, 0.0, -36.0), 90.0, false],
		[Vector3(-6.2, 0.0, -50.0), -90.0, true],
		[Vector3(6.2, 0.0, -64.0), 90.0, false],
		[Vector3(-14.0, 0.0, -84.0), -90.0, false],
		[Vector3(14.0, 0.0, -84.0), 90.0, false],
		[Vector3(-14.0, 0.0, -104.0), -90.0, false],
		[Vector3(14.0, 0.0, -104.0), 90.0, false],
		[Vector3(-34.0, 0.0, -25.5), 180.0, false],
		[Vector3(34.0, 0.0, -25.5), 180.0, false],
		[Vector3(-34.0, 0.0, -68.5), 0.0, false],
		[Vector3(34.0, 0.0, -68.5), 0.0, false],
		[Vector3(-56.5, 0.0, -86.0), 90.0, false],
		[Vector3(-56.5, 0.0, -108.0), 90.0, false],
		[Vector3(-56.5, 0.0, -130.0), 90.0, false],
		[Vector3(-67.5, 0.0, -164.0), -90.0, false],
		[Vector3(56.5, 0.0, -86.0), -90.0, false],
		[Vector3(56.5, 0.0, -108.0), -90.0, false],
		[Vector3(56.5, 0.0, -130.0), -90.0, false],
		[Vector3(67.5, 0.0, -164.0), 90.0, false],
		[Vector3(20.5, 0.0, -126.0), 90.0, false],
		[Vector3(-5.0, 0.0, -152.0), -90.0, true],
		[Vector3(5.0, 0.0, -172.0), 90.0, false],
		[Vector3(-24.0, 0.0, -185.5), 0.0, false],
		[Vector3(24.0, 0.0, -185.5), 0.0, false],
	]
	for i in range(lamp_configs.size()):
		var cfg: Array = lamp_configs[i]
		var lamp := lamp_ps.instantiate()
		lamp.name = "StreetLamp_%d" % i
		lamp.position = cfg[0]
		lamp.rotation_degrees = Vector3(0.0, cfg[1], 0.0)
		lamp.set("b_flicker", cfg[2])
		lamps_container.add_child(lamp)
		lamp.owner = root


func _build_gameplay_actors(root: Node3D) -> void:
	var gameplay := Node3D.new()
	gameplay.name = "GameplayActors"
	root.add_child(gameplay)
	gameplay.owner = root

	var train := Node3D.new()
	train.name = "Elektrichka"
	train.position = Vector3(0.0, 0.36, -4.4)
	train.set_script(load("res://scripts/world/selyatino_elektrichka.gd"))
	gameplay.add_child(train)
	train.owner = root
	var train_model: Node3D = load(MODEL_PATHS["SM_Elektrichka_Car"]).instantiate()
	train_model.name = "Model"
	train.add_child(train_model)
	train_model.owner = root
	_add_box_body(train, root, "TrainCollision", Vector3(0.3, 2.45, 0.0), Vector3(21.4, 4.9, 3.5), 1)
	for hz in [-0.95, 0.95]:
		var hl := SpotLight3D.new()
		hl.name = "TrainHeadlight_%s" % ("L" if hz < 0 else "R")
		hl.position = Vector3(11.05, 1.55, hz)
		hl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		hl.light_color = Color(1.0, 0.94, 0.78)
		hl.light_energy = 5.0
		hl.spot_range = 35.0
		hl.spot_angle = 32.0
		train.add_child(hl)
		hl.owner = root

	_spawn_note(
		gameplay, root, "Note_StationTimetable",
		Vector3(-6.0, 1.68, 1.25),
		"Объявление на станции",
		"Последний автобус с Киевского шоссе уходит в 23:40.\nПроход к лесопарку открыт через сторожа в ДК «Мечта».\nПереходите пути по деревянному настилу."
	)
	_spawn_note(
		gameplay, root, "Note_CourtyardJanitor",
		Vector3(6.8, 0.38, -47.0),
		"Записка дворника",
		"Кто-то обронил пропуск в ДК «Мечта» на ящике у старых гаражей во дворе слева.\nКлючи от вишнёвой «семёрки» (ВАЗ-2107) оставили в замке зажигания — можно прокатиться по посёлку мимо РБ №5 и ТЦ!"
	)
	_spawn_note(
		gameplay, root, "Note_DKPoster",
		Vector3(-2.6, 1.95, -109.0),
		"Афиша ДК «Мечта»",
		"Сегодня в 19:00 — вечерний кинопоказ.\nПосле 21:00 по всем вопросам обращаться к сторожу Петровичу у входа.\nВыход в лесопарк к остановке — через калитку справа за зданием ДК."
	)
	_spawn_note(
		gameplay, root, "Note_ForestGazebo",
		Vector3(-8.0, 0.62, -162.0),
		"Забытый билет в беседке",
		"До Киевского шоссе осталась сотня шагов. Слышно, как вдалеке проносятся машины.\nАвтобусная остановка прямо у выхода из лесопарка."
	)

	var pass_crate_mat := SelyatinoMaterialHelper.make_world_pbr_material("Mat_Wood_Bench", 1.0, true, Color.WHITE)
	_add_box_collider_mesh(
		gameplay, root, "PassCrate",
		Vector3(-10.5, 0.35, -56.0), Vector3(0.85, 0.70, 0.85), pass_crate_mat
	)

	var pass_pickup := Node3D.new()
	pass_pickup.name = "Pickup_SelyatinoPass"
	pass_pickup.position = Vector3(-10.5, 0.72, -56.0)
	pass_pickup.set_script(load("res://scripts/interactables/selyatino_pickup.gd"))
	pass_pickup.set("item_id", "Key_SelyatinoPass")
	pass_pickup.set("item_display_name", "Пропуск в ДК «Мечта»")
	pass_pickup.set("item_description", "Ламинированный пропуск сотрудника ДК «Мечта» с печатью посёлка Селятино.")
	pass_pickup.set("item_category", 0)
	pass_pickup.set("b_is_note_only", false)
	pass_pickup.set("b_advance_quest_on_pickup", true)
	pass_pickup.set("target_quest_stage", 2)
	gameplay.add_child(pass_pickup)
	pass_pickup.owner = root

	var pass_model: Node3D = load(MODEL_PATHS["SM_Pass_Card"]).instantiate()
	pass_model.name = "Model"
	pass_model.scale = Vector3(1.8, 1.8, 1.8)
	pass_pickup.add_child(pass_model)
	pass_model.owner = root

	var pass_glow := OmniLight3D.new()
	pass_glow.name = "PassHighlight"
	pass_glow.position = Vector3(0.0, 0.35, 0.0)
	pass_glow.light_color = Color(0.65, 0.85, 1.0)
	pass_glow.light_energy = 0.8
	pass_glow.omni_range = 3.0
	pass_pickup.add_child(pass_glow)
	pass_glow.owner = root

	_add_interact_area(pass_pickup, root, "InteractArea", Vector3(0.0, 0.15, 0.0), Vector3(0.9, 0.7, 0.9))

	_spawn_vaz_2107(gameplay, root, Vector3(11.5, 0.08, -47.5))

	_spawn_door(
		gameplay, root, "DK_Entrance_Door",
		Vector3(-0.60, 0.90, -109.02),
		"Key_SelyatinoPass",
		"Дверь ДК «Мечта» заперта. Нужен пропуск.",
		"Вы открыли дверь ДК «Мечта».",
		-95.0, false, 2
	)

	var petrovich := Node3D.new()
	petrovich.name = "PetrovichNPC"
	petrovich.position = Vector3(1.8, 0.90, -108.2)
	petrovich.set_script(load("res://scripts/interactables/selyatino_npc.gd"))
	petrovich.set("npc_name", "Сторож Петрович")
	petrovich.set("is_petrovich", true)
	gameplay.add_child(petrovich)
	petrovich.owner = root

	var guard_model: Node3D = load(MODEL_PATHS["SM_NPC_Guard"]).instantiate()
	guard_model.name = "Model"
	petrovich.add_child(guard_model)
	guard_model.owner = root

	var guard_body := StaticBody3D.new()
	guard_body.name = "GuardCollision"
	guard_body.collision_layer = 1
	guard_body.collision_mask = 1
	petrovich.add_child(guard_body)
	guard_body.owner = root
	var guard_col := CollisionShape3D.new()
	guard_col.position = Vector3(0.0, 0.93, 0.0)
	var guard_shape := CapsuleShape3D.new()
	guard_shape.radius = 0.42
	guard_shape.height = 1.86
	guard_col.shape = guard_shape
	guard_body.add_child(guard_col)
	guard_col.owner = root

	var porch_light := OmniLight3D.new()
	porch_light.name = "PorchLight"
	porch_light.position = Vector3(-0.9, 3.2, 0.6)
	porch_light.light_color = Color(1.0, 0.80, 0.50)
	porch_light.light_energy = 2.6
	porch_light.omni_range = 12.0
	petrovich.add_child(porch_light)
	porch_light.owner = root

	_spawn_door(
		gameplay, root, "ForestGate_Door",
		Vector3(19.8, 0.0, -132.0),
		"Key_ForestGate",
		"Калитка в лесопарк заперта. Попросите ключ у сторожа Петровича в ДК «Мечта».",
		"Калитка в лесопарк открыта!",
		-95.0, false, 3
	)

	var bus_stop := Node3D.new()
	bus_stop.name = "BusStopFinale"
	bus_stop.position = Vector3(4.0, 1.0, -186.0)
	bus_stop.set_script(load("res://scripts/interactables/selyatino_interactable.gd"))
	bus_stop.set("interaction_prompt", "[E] Сесть на автобус до Москвы")
	bus_stop.set("notification_message", "Вы успешно добрались до Киевского шоссе! История «Селятино» пройдена.")
	bus_stop.set("b_advance_quest_stage", true)
	bus_stop.set("target_quest_stage", 4)
	bus_stop.set("required_stage", 3)
	bus_stop.set("stage_locked_message", "Автобус скоро подойдёт, но сначала нужно поговорить со сторожем Петровичем в ДК «Мечта».")
	bus_stop.set("b_one_time_interaction", true)
	gameplay.add_child(bus_stop)
	bus_stop.owner = root

	_add_interact_area(bus_stop, root, "BusStopArea", Vector3(0.0, 0.2, 0.0), Vector3(4.4, 2.2, 2.2))

	var bus_light := OmniLight3D.new()
	bus_light.name = "BusStopLight"
	bus_light.position = Vector3(0.0, 1.4, 0.0)
	bus_light.light_color = Color(0.95, 0.85, 0.65)
	bus_light.light_energy = 2.0
	bus_light.omni_range = 10.0
	bus_stop.add_child(bus_light)
	bus_light.owner = root


func _spawn_vaz_2107(parent: Node3D, root: Node3D, pos: Vector3) -> void:
	var car := VehicleBody3D.new()
	car.name = "VAZ2107"
	car.position = pos
	car.collision_layer = 2
	car.collision_mask = 3
	car.mass = 1050.0
	car.center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	car.center_of_mass = Vector3(0.0, 0.36, -0.05)
	car.set_script(load("res://scripts/world/selyatino_vehicle.gd"))
	parent.add_child(car)
	car.owner = root

	var car_model: Node3D = load(MODEL_PATHS["SM_VAZ_2107"]).instantiate()
	car_model.name = "Model"
	car.add_child(car_model)
	car_model.owner = root

	var lower_col := CollisionShape3D.new()
	lower_col.name = "ChassisLowerCol"
	lower_col.position = Vector3(0.0, 0.56, 0.0)
	var lower_shape := BoxShape3D.new()
	lower_shape.size = Vector3(1.56, 0.60, 4.08)
	lower_col.shape = lower_shape
	car.add_child(lower_col)
	lower_col.owner = root

	var cabin_col := CollisionShape3D.new()
	cabin_col.name = "ChassisCabinCol"
	cabin_col.position = Vector3(0.0, 1.12, 0.14)
	var cabin_shape := BoxShape3D.new()
	cabin_shape.size = Vector3(1.32, 0.54, 1.88)
	cabin_col.shape = cabin_shape
	car.add_child(cabin_col)
	cabin_col.owner = root

	var wheel_specs := [
		["WheelFL", Vector3(-0.68, 0.445, -1.22), true, false],
		["WheelFR", Vector3(0.68, 0.445, -1.22), true, false],
		["WheelRL", Vector3(-0.68, 0.445, 1.22), false, true],
		["WheelRR", Vector3(0.68, 0.445, 1.22), false, true],
	]
	for ws in wheel_specs:
		var wh := VehicleWheel3D.new()
		wh.name = ws[0]
		wh.position = ws[1]
		wh.use_as_steering = ws[2]
		wh.use_as_traction = ws[3]
		wh.wheel_radius = 0.295
		wh.wheel_rest_length = 0.18
		wh.suspension_travel = 0.22
		wh.suspension_stiffness = 58.0
		wh.damping_compression = 4.8
		wh.damping_relaxation = 5.6
		wh.wheel_friction_slip = 3.4
		wh.wheel_roll_influence = 0.10
		car.add_child(wh)
		wh.owner = root

	var door_area := Area3D.new()
	door_area.name = "DriverDoorArea"
	door_area.position = Vector3(-1.18, 0.85, -0.05)
	door_area.collision_layer = 4
	door_area.collision_mask = 2
	car.add_child(door_area)
	door_area.owner = root
	var door_col := CollisionShape3D.new()
	door_col.name = "CollisionShape3D"
	var door_box := BoxShape3D.new()
	door_box.size = Vector3(1.35, 1.85, 2.15)
	door_col.shape = door_box
	door_area.add_child(door_col)
	door_col.owner = root

	var int_cam := Camera3D.new()
	int_cam.name = "InteriorCamera"
	int_cam.position = Vector3(-0.34, 1.15, 0.02)
	int_cam.rotation_degrees = Vector3(-3.5, 0.0, 0.0)
	int_cam.fov = 76.0
	int_cam.near = 0.06
	car.add_child(int_cam)
	int_cam.owner = root

	var boom := Node3D.new()
	boom.name = "ThirdPersonBoom"
	boom.position = Vector3(0.0, 1.25, 0.0)
	car.add_child(boom)
	boom.owner = root
	var tp_cam := Camera3D.new()
	tp_cam.name = "ThirdPersonCamera"
	tp_cam.position = Vector3(0.0, 0.95, 4.9)
	tp_cam.rotation_degrees = Vector3(-10.0, 0.0, 0.0)
	tp_cam.fov = 68.0
	boom.add_child(tp_cam)
	tp_cam.owner = root

	for side in ["Left", "Right"]:
		var hl := SpotLight3D.new()
		hl.name = "%sHeadlight" % side
		hl.position = Vector3(-0.51 if side == "Left" else 0.51, 0.70, -2.02)
		hl.light_color = Color(1.0, 0.94, 0.78)
		hl.light_energy = 7.5
		hl.spot_range = 42.0
		hl.spot_angle = 40.0
		hl.visible = false
		car.add_child(hl)
		hl.owner = root

	var brake_light := OmniLight3D.new()
	brake_light.name = "BrakeGlowLight"
	brake_light.position = Vector3(0.0, 0.70, 2.22)
	brake_light.light_color = Color(1.0, 0.08, 0.04)
	brake_light.light_energy = 1.2
	brake_light.omni_range = 4.5
	brake_light.visible = false
	car.add_child(brake_light)
	brake_light.owner = root


func _build_zone_triggers(root: Node3D) -> void:
	var triggers := Node3D.new()
	triggers.name = "ZoneTriggers"
	root.add_child(triggers)
	triggers.owner = root

	var configs := [
		["ZoneTrigger_Station", "Станция Селятино", "", false, 0, 0, Vector3(0.0, 1.5, 0.0), Vector3(60.0, 6.0, 18.0)],
		["ZoneTrigger_Courtyards", "Дворы и панельки", "Вы перешли пути и вышли во дворы Селятино.", true, 0, 1, Vector3(0.0, 2.0, -42.0), Vector3(75.0, 6.0, 14.0)],
		["ZoneTrigger_DKMechta", "ДК «Мечта»", "Центральная площадь перед ДК «Мечта».", false, 1, 2, Vector3(0.0, 2.0, -94.0), Vector3(45.0, 6.0, 14.0)],
		["ZoneTrigger_Hospital", "Селятинская РБ №5", "Вы подъехали к Селятинской районной больнице №5.", false, 0, 0, Vector3(-74.0, 2.0, -108.0), Vector3(26.0, 6.0, 48.0)],
		["ZoneTrigger_ShoppingCenter", "Торговый центр «Селятино»", "Парковка у Торгового центра «Селятино».", false, 0, 0, Vector3(74.0, 2.0, -108.0), Vector3(26.0, 6.0, 46.0)],
		["ZoneTrigger_ForestPark", "Лесопарк у Киевского шоссе", "Впереди шумит Киевское шоссе.", false, 2, 3, Vector3(0.0, 2.0, -162.0), Vector3(90.0, 6.0, 16.0)],
	]

	var zone_script := load("res://scripts/world/selyatino_zone_trigger.gd")
	for cfg in configs:
		var area := Area3D.new()
		area.name = cfg[0]
		area.position = cfg[6]
		area.collision_layer = 0
		area.collision_mask = 2
		area.set_script(zone_script)
		area.set("zone_display_name", cfg[1])
		area.set("entry_notification", cfg[2])
		area.set("b_advance_quest_on_enter", cfg[3])
		area.set("expected_current_stage", cfg[4])
		area.set("next_stage", cfg[5])
		triggers.add_child(area)
		area.owner = root

		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var box := BoxShape3D.new()
		box.size = cfg[7]
		col.shape = box
		area.add_child(col)
		col.owner = root


func _spawn_fbx_prop(parent: Node3D, root: Node3D, node_name: String, mesh_name: String, pos: Vector3, rot_deg: Vector3, with_collision: bool) -> Node3D:
	if not MODEL_PATHS.has(mesh_name):
		printerr("[BuildMap] Unknown model: ", mesh_name)
		return null

	var wrapper := Node3D.new()
	wrapper.name = node_name
	wrapper.position = pos
	wrapper.rotation_degrees = rot_deg
	parent.add_child(wrapper)
	wrapper.owner = root

	var ps: PackedScene = load(MODEL_PATHS[mesh_name])
	var model_inst := ps.instantiate()
	model_inst.name = "Model"
	wrapper.add_child(model_inst)
	model_inst.owner = root

	if with_collision:
		_add_prop_colliders(wrapper, root, model_inst, mesh_name)

	return wrapper


func _add_prop_colliders(wrapper: Node3D, root: Node3D, model_root: Node3D, mesh_name: String) -> void:
	var static_body := StaticBody3D.new()
	static_body.name = "StaticCollision"
	static_body.collision_layer = 1
	static_body.collision_mask = 1
	wrapper.add_child(static_body)
	static_body.owner = root

	# Lightweight primitive colliders for buildings, trees, fences & props (keeps Map_Selyatino.tscn tiny & physics super fast)
	match mesh_name:
		"SM_Pine_Tree_A", "SM_Pine_Tree_B", "SM_Birch_Tree":
			_add_cyl_col(static_body, root, "TrunkCol", Vector3(0.0, 4.0, 0.0), 0.34, 8.0)
			return
		"SM_Panelka_5Floor":
			_add_box_col(static_body, root, "BodyCol", Vector3(0.0, 8.0, 0.0), Vector3(44.2, 16.0, 12.6))
			return
		"SM_Panelka_9Floor":
			_add_box_col(static_body, root, "BodyCol", Vector3(0.0, 14.0, 0.0), Vector3(36.2, 28.0, 13.0))
			return
		"SM_Brick_House_5Floor":
			_add_box_col(static_body, root, "BodyCol", Vector3(0.0, 8.25, 0.0), Vector3(38.2, 16.5, 12.6))
			return
		"SM_Hospital_RB5":
			_add_box_col(static_body, root, "MainWingCol", Vector3(0.0, 9.0, 0.0), Vector3(44.2, 18.0, 15.2))
			_add_box_col(static_body, root, "ReceptionCol", Vector3(0.0, 2.9, 10.1), Vector3(13.2, 5.8, 5.4))
			_add_cyl_col(static_body, root, "CanopyColL", Vector3(-6.2, 2.0, 15.9), 0.25, 4.0)
			_add_cyl_col(static_body, root, "CanopyColR", Vector3(6.2, 2.0, 15.9), 0.25, 4.0)
			return
		"SM_Shopping_Center":
			_add_box_col(static_body, root, "MainCol", Vector3(0.0, 4.75, 0.0), Vector3(32.2, 9.5, 15.4))
			_add_box_col(static_body, root, "VestibuleCol", Vector3(0.0, 2.1, 8.7), Vector3(5.4, 4.2, 2.6))
			return
		"SM_Concrete_Fence":
			_add_box_col(static_body, root, "FenceCol", Vector3(0.0, 1.1, 0.0), Vector3(4.0, 2.2, 0.30))
			return
		"SM_Garage_Box":
			_add_box_col(static_body, root, "GarageCol", Vector3(0.0, 1.35, 0.0), Vector3(4.0, 2.7, 6.4))
			return
		"SM_Kiosk_Pavilion":
			_add_box_col(static_body, root, "KioskCol", Vector3(0.0, 1.45, 0.0), Vector3(4.2, 2.9, 2.8))
			return
		"SM_Bench_Park", "SM_Station_Bench":
			_add_box_col(static_body, root, "BenchCol", Vector3(0.0, 0.45, 0.0), Vector3(2.1, 0.9, 0.65))
			return
		"SM_Trash_Bin":
			_add_cyl_col(static_body, root, "BinCol", Vector3(0.0, 0.42, 0.0), 0.26, 0.84)
			return
		"SM_Station_Sign":
			_add_cyl_col(static_body, root, "PostL", Vector3(-1.4, 1.35, 0.0), 0.08, 2.7)
			_add_cyl_col(static_body, root, "PostR", Vector3(1.4, 1.35, 0.0), 0.08, 2.7)
			return
		"SM_Road_Sign":
			_add_cyl_col(static_body, root, "PostL", Vector3(-0.75, 1.45, 0.0), 0.06, 2.9)
			_add_cyl_col(static_body, root, "PostR", Vector3(0.75, 1.45, 0.0), 0.06, 2.9)
			return
		"SM_Highway_Kyivskoye":
			_add_box_col(static_body, root, "RoadDeck", Vector3(0.0, 0.08, 0.0), Vector3(40.0, 0.16, 16.4))
			_add_box_col(static_body, root, "GuardrailN", Vector3(0.0, 0.45, -8.65), Vector3(40.0, 0.9, 0.25))
			_add_box_col(static_body, root, "GuardrailS", Vector3(0.0, 0.45, 8.65), Vector3(40.0, 0.9, 0.25))
			return

	# Shared cached trimesh for detailed walkable / irregular structures
	var stack: Array = [[model_root, Transform3D.IDENTITY]]
	var idx := 0
	while not stack.is_empty():
		var item: Array = stack.pop_back()
		var n: Node = item[0]
		var xf: Transform3D = item[1]
		if n is Node3D and n != model_root:
			xf = xf * n.transform
		if n is MeshInstance3D and n.mesh:
			var col := CollisionShape3D.new()
			col.name = "Col_%d" % idx
			col.transform = xf
			if not _trimesh_cache.has(n.mesh):
				_trimesh_cache[n.mesh] = n.mesh.create_trimesh_shape()
			col.shape = _trimesh_cache[n.mesh]
			static_body.add_child(col)
			col.owner = root
			idx += 1
		for c in n.get_children():
			stack.append([c, xf])


func _add_box_col(parent: Node3D, root: Node3D, col_name: String, pos: Vector3, size: Vector3) -> void:
	var col := CollisionShape3D.new()
	col.name = col_name
	col.position = pos
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	parent.add_child(col)
	col.owner = root


func _add_cyl_col(parent: Node3D, root: Node3D, col_name: String, pos: Vector3, rad: float, h: float) -> void:
	var col := CollisionShape3D.new()
	col.name = col_name
	col.position = pos
	var shape := CylinderShape3D.new()
	shape.radius = rad
	shape.height = h
	col.shape = shape
	parent.add_child(col)
	col.owner = root


func _spawn_note(parent: Node3D, root: Node3D, node_name: String, pos: Vector3, title: String, body: String) -> void:
	var note := Node3D.new()
	note.name = node_name
	note.position = pos
	note.set_script(load("res://scripts/interactables/selyatino_pickup.gd"))
	note.set("item_display_name", title)
	note.set("item_description", body)
	note.set("b_is_note_only", true)
	parent.add_child(note)
	note.owner = root

	var paper_mi := MeshInstance3D.new()
	paper_mi.name = "PaperMesh"
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(0.32, 0.02, 0.24)
	var paper_mat := StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.92, 0.89, 0.78)
	paper_mat.emission_enabled = true
	paper_mat.emission = Color(0.95, 0.88, 0.65)
	paper_mat.emission_energy_multiplier = 0.25
	box_mesh.material = paper_mat
	paper_mi.mesh = box_mesh
	note.add_child(paper_mi)
	paper_mi.owner = root

	_add_interact_area(note, root, "NoteArea", Vector3(0.0, 0.1, 0.0), Vector3(0.7, 0.6, 0.7))


func _spawn_door(
	parent: Node3D,
	root: Node3D,
	node_name: String,
	pos: Vector3,
	key_id: String,
	locked_msg: String,
	unlocked_msg: String,
	angle_deg: float,
	adv_quest: bool,
	target_stage: int
) -> void:
	var door := Node3D.new()
	door.name = node_name
	door.position = pos
	door.set_script(load("res://scripts/interactables/selyatino_door.gd"))
	door.set("required_key_item_id", key_id)
	door.set("locked_message", locked_msg)
	door.set("unlocked_message", unlocked_msg)
	door.set("open_angle", angle_deg)
	door.set("b_advance_quest_stage_on_open", adv_quest)
	door.set("target_quest_stage", target_stage)
	parent.add_child(door)
	door.owner = root

	var model: Node3D = load(MODEL_PATHS["SM_DK_Door"]).instantiate()
	model.name = "Model"
	door.add_child(model)
	model.owner = root

	_add_box_body(door, root, "DoorCollision", Vector3(0.60, 1.15, 0.0), Vector3(1.20, 2.30, 0.22), 1)


func _add_visual_box(parent: Node3D, root: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.position = pos
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	mi.mesh = bm
	parent.add_child(mi)
	mi.owner = root
	return mi


func _add_box_collider_mesh(parent: Node3D, root: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := _add_visual_box(parent, root, node_name, pos, size, mat)

	var sb := StaticBody3D.new()
	sb.name = "StaticBody3D"
	sb.collision_layer = 1
	sb.collision_mask = 1
	mi.add_child(sb)
	sb.owner = root

	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	sb.add_child(col)
	col.owner = root
	return mi


func _add_box_body(parent: Node3D, root: Node3D, node_name: String, pos: Vector3, size: Vector3, layer: int) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = node_name
	sb.collision_layer = layer
	sb.collision_mask = 1
	parent.add_child(sb)
	sb.owner = root

	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	col.position = pos
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	sb.add_child(col)
	col.owner = root
	return sb


func _add_interact_area(parent: Node3D, root: Node3D, node_name: String, pos: Vector3, size: Vector3) -> Area3D:
	var area := Area3D.new()
	area.name = node_name
	area.position = pos
	area.collision_layer = 4
	area.collision_mask = 0
	parent.add_child(area)
	area.owner = root

	var col := CollisionShape3D.new()
	col.name = "CollisionShape3D"
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	area.add_child(col)
	col.owner = root
	return area
