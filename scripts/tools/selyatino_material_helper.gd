class_name SelyatinoMaterialHelper
extends RefCounted

const TEX_DIR := "res://assets/textures"

# [metallic, specular, fallback_roughness, normal_scale, clearcoat, emission_strength, emission_col]
const MATERIAL_SPECS := {
	"Mat_VAZ_Paint_Cherry": [0.35, 0.65, 0.14, 0.35, 0.92, 0.0, Color.BLACK],
	"Mat_VAZ_Chrome": [0.96, 0.85, 0.10, 0.20, 0.25, 0.0, Color.BLACK],
	"Mat_VAZ_Plastic_Black": [0.0, 0.45, 0.66, 0.70, 0.0, 0.0, Color.BLACK],
	"Mat_VAZ_Dashboard_Plastic": [0.0, 0.45, 0.58, 0.75, 0.0, 0.0, Color.BLACK],
	"Mat_VAZ_Fabric_Seat": [0.0, 0.25, 0.90, 0.95, 0.0, 0.0, Color.BLACK],
	"Mat_VAZ_Rubber_Tire": [0.0, 0.35, 0.84, 0.95, 0.0, 0.0, Color.BLACK],
	"Mat_VAZ_Steel_Rim": [0.76, 0.60, 0.28, 0.35, 0.0, 0.0, Color.BLACK],
	"Mat_VAZ_Amber_Signal": [0.05, 0.65, 0.18, 0.0, 0.60, 0.12, Color(0.92, 0.45, 0.05)],
	"Mat_Concrete_Panel": [0.0, 0.35, 0.86, 0.90, 0.0, 0.0, Color.BLACK],
	"Mat_Concrete_Dark": [0.0, 0.35, 0.90, 0.95, 0.0, 0.0, Color.BLACK],
	"Mat_Concrete_Platform": [0.0, 0.38, 0.84, 0.90, 0.0, 0.0, Color.BLACK],
	"Mat_Yellow_Safety": [0.0, 0.45, 0.58, 0.65, 0.0, 0.0, Color.BLACK],
	"Mat_Asphalt_Wet": [0.0, 0.55, 0.56, 1.05, 0.0, 0.0, Color.BLACK],
	"Mat_Road_Marking": [0.0, 0.40, 0.62, 0.55, 0.0, 0.0, Color.BLACK],
	"Mat_Brick_Red": [0.0, 0.35, 0.86, 1.15, 0.0, 0.0, Color.BLACK],
	"Mat_Brick_Ochre": [0.0, 0.35, 0.84, 1.10, 0.0, 0.0, Color.BLACK],
	"Mat_Brick_Hospital": [0.0, 0.38, 0.80, 0.95, 0.0, 0.0, Color.BLACK],
	"Mat_Plaster_White": [0.0, 0.35, 0.78, 0.75, 0.0, 0.0, Color.BLACK],
	"Mat_Mall_Facade": [0.35, 0.55, 0.38, 0.65, 0.25, 0.0, Color.BLACK],
	"Mat_Metal_Dark": [0.84, 0.60, 0.46, 0.55, 0.0, 0.0, Color.BLACK],
	"Mat_Metal_Rust": [0.45, 0.45, 0.76, 1.05, 0.0, 0.0, Color.BLACK],
	"Mat_Metal_Galvanized": [0.82, 0.60, 0.38, 0.50, 0.0, 0.0, Color.BLACK],
	"Mat_Rail_Steel": [0.92, 0.75, 0.26, 0.40, 0.0, 0.0, Color.BLACK],
	"Mat_Wood_Dark": [0.0, 0.35, 0.84, 1.00, 0.0, 0.0, Color.BLACK],
	"Mat_Wood_Bench": [0.0, 0.40, 0.74, 0.90, 0.0, 0.0, Color.BLACK],
	"Mat_Glass_Dark": [0.22, 0.75, 0.08, 0.15, 0.85, 0.0, Color.BLACK],
	"Mat_Train_Grey": [0.28, 0.55, 0.36, 0.35, 0.20, 0.0, Color.BLACK],
	"Mat_Train_Red": [0.20, 0.55, 0.34, 0.30, 0.20, 0.0, Color.BLACK],
	"Mat_Playground_Blue": [0.0, 0.50, 0.44, 0.45, 0.15, 0.0, Color.BLACK],
	"Mat_Playground_Yellow": [0.0, 0.50, 0.46, 0.45, 0.15, 0.0, Color.BLACK],
	"Mat_Pine_Bark": [0.0, 0.25, 0.92, 1.25, 0.0, 0.0, Color.BLACK],
	"Mat_Pine_Needles": [0.0, 0.30, 0.82, 1.05, 0.0, 0.0, Color.BLACK],
	"Mat_Birch_Bark": [0.0, 0.30, 0.78, 1.10, 0.0, 0.0, Color.BLACK],
	"Mat_Birch_Leaves": [0.0, 0.35, 0.76, 0.90, 0.0, 0.0, Color.BLACK],
	"Mat_Ground_Forest": [0.0, 0.25, 0.94, 1.15, 0.0, 0.0, Color.BLACK],
	"Mat_Cloth_Coat": [0.0, 0.25, 0.88, 0.80, 0.0, 0.0, Color.BLACK],
	"Mat_Fur_Hat": [0.0, 0.20, 0.94, 1.00, 0.0, 0.0, Color.BLACK],
	"Mat_Water_Fountain": [0.0, 0.85, 0.08, 0.45, 0.85, 0.0, Color.BLACK],
}

const SIGN_TEXTURE_SPECS := {
	"Mat_VAZ_Interior_Gauges": ["Tex_VAZ2107_Gauges.png", 0.22, 0.0, 0.65],
	"Mat_VAZ_Plate": ["Tex_VAZ2107_Plate.png", 0.40, 0.15, 0.0],
	"Mat_Sign_Station": ["Tex_Sign_Station.png", 0.35, 0.05, 0.25],
	"Mat_Sign_DK_Mechta": ["Tex_Sign_DK_Mechta.png", 0.25, 0.0, 1.50],
	"Mat_Sign_Hospital_RB5": ["Tex_Sign_Hospital_RB5.png", 0.32, 0.0, 0.45],
	"Mat_Sign_Shopping_Center": ["Tex_Sign_Shopping_Center.png", 0.24, 0.0, 1.25],
	"Mat_Sign_Bus_Stop": ["Tex_Sign_Bus_Stop.png", 0.35, 0.05, 0.20],
	"Mat_Sign_Kiosk": ["Tex_Sign_Kiosk.png", 0.35, 0.0, 0.55],
	"Mat_Sign_Road_Town": ["Tex_Sign_Road_Town.png", 0.35, 0.05, 0.10],
}


static func _load_tex(filename: String) -> Texture2D:
	var path := "%s/%s" % [TEX_DIR, filename]
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is Texture2D:
			return res
	return null


static func enhance_material(mat: Material) -> void:
	if not (mat is StandardMaterial3D):
		return
	var sm := mat as StandardMaterial3D
	var mat_name := sm.resource_name
	if mat_name.is_empty():
		return

	# Clean up Blender FBX default black emission flag
	if mat_name == "Mat_VAZ_Glass":
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.albedo_texture = null
		sm.albedo_color = Color(0.14, 0.26, 0.28, 0.26)
		sm.roughness = 0.04
		sm.metallic = 0.12
		sm.metallic_specular = 0.85
		sm.clearcoat_enabled = true
		sm.clearcoat = 1.0
		sm.clearcoat_roughness = 0.03
		sm.emission_enabled = false
		sm.normal_enabled = false
		return

	if mat_name == "Mat_VAZ_Headlight_Emissive":
		sm.albedo_color = Color(0.95, 0.94, 0.86, 1.0)
		sm.roughness = 0.08
		sm.metallic = 0.15
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.93, 0.76, 1.0)
		sm.emission_energy_multiplier = 0.4
		return

	if mat_name == "Mat_VAZ_Taillight_Emissive":
		sm.albedo_color = Color(0.75, 0.04, 0.04, 1.0)
		sm.roughness = 0.12
		sm.metallic = 0.10
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.06, 0.03, 1.0)
		sm.emission_energy_multiplier = 0.5
		return

	if mat_name == "Mat_Glass_WarmLit":
		sm.albedo_color = Color(0.95, 0.76, 0.42, 1.0)
		sm.roughness = 0.16
		sm.metallic = 0.10
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.74, 0.35, 1.0)
		sm.emission_energy_multiplier = 2.0
		return

	if mat_name == "Mat_Sodium_Glow":
		sm.albedo_color = Color(1.0, 0.82, 0.45, 1.0)
		sm.roughness = 0.20
		sm.emission_enabled = true
		sm.emission = Color(1.0, 0.72, 0.30, 1.0)
		sm.emission_energy_multiplier = 5.5
		return

	if SIGN_TEXTURE_SPECS.has(mat_name):
		var sspec: Array = SIGN_TEXTURE_SPECS[mat_name]
		var sign_tex := _load_tex(sspec[0])
		if sign_tex:
			sm.albedo_texture = sign_tex
			sm.albedo_color = Color.WHITE
		sm.roughness = sspec[1]
		sm.metallic = sspec[2]
		var e_str: float = sspec[3]
		if e_str > 0.0 and sign_tex:
			sm.emission_enabled = true
			sm.emission = Color.WHITE
			sm.emission_texture = sign_tex
			sm.emission_energy_multiplier = e_str
		else:
			sm.emission_enabled = false
		return

	if MATERIAL_SPECS.has(mat_name):
		var spec: Array = MATERIAL_SPECS[mat_name]
		var alb := _load_tex("%s_albedo.png" % mat_name)
		var nrm := _load_tex("%s_normal.png" % mat_name)
		var rgh := _load_tex("%s_roughness.png" % mat_name)

		if alb:
			sm.albedo_texture = alb
			sm.albedo_color = Color.WHITE
		if nrm:
			sm.normal_enabled = true
			sm.normal_texture = nrm
			sm.normal_scale = spec[3]
		if rgh:
			sm.roughness_texture = rgh
			sm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			sm.roughness = 1.0
		else:
			sm.roughness = spec[2]

		sm.metallic = spec[0]
		sm.metallic_specular = spec[1]

		var cc: float = spec[4]
		if cc > 0.0:
			sm.clearcoat_enabled = true
			sm.clearcoat = cc
			sm.clearcoat_roughness = 0.05
		else:
			sm.clearcoat_enabled = false

		var em_str: float = spec[5]
		if em_str > 0.0:
			sm.emission_enabled = true
			sm.emission = spec[6]
			sm.emission_energy_multiplier = em_str
		else:
			sm.emission_enabled = false
		return

	# Any remaining simple solid FBX materials: strip false FBX black emission
	if sm.emission_enabled and sm.emission.r < 0.02 and sm.emission.g < 0.02 and sm.emission.b < 0.02:
		sm.emission_enabled = false
	if mat_name == "Mat_Sign_Red":
		sm.roughness = 0.35
		sm.emission_enabled = true
		sm.emission = Color(0.85, 0.12, 0.12)
		sm.emission_energy_multiplier = 0.55
	elif mat_name == "Mat_Sign_Blue":
		sm.roughness = 0.38
		sm.emission_enabled = false
	elif mat_name == "Mat_Sign_White":
		sm.roughness = 0.42
		sm.emission_enabled = false


static func make_world_pbr_material(mat_name: String, uv_scale: float = 0.25, triplanar: bool = true, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var sm := StandardMaterial3D.new()
	sm.resource_name = mat_name
	enhance_material(sm)
	sm.albedo_color = tint
	if triplanar:
		sm.uv1_triplanar = true
		sm.uv1_world_triplanar = true
		sm.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	else:
		sm.uv1_scale = Vector3(uv_scale, uv_scale, 1.0)
	return sm
