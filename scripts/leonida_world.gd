extends Node3D

var _env : Environment
var _sky_mat : ProceduralSkyMaterial
var _sun : DirectionalLight3D

func _ready() -> void:
	_setup_environment()
	_setup_sun()
	_setup_camera()
	_setup_reference_ground()

func _setup_environment() -> void:
	var env := Environment.new()
	_env = env
	env.background_mode = Environment.BG_SKY

	var sky_mat := ProceduralSkyMaterial.new()
	_sky_mat = sky_mat
	sky_mat.sky_top_color = Color("#2b1c48")
	sky_mat.sky_horizon_color = Color("#ff6b52")
	sky_mat.sky_curve = 0.18
	sky_mat.sky_energy_multiplier = 1.1
	sky_mat.ground_bottom_color = Color("#161224")
	sky_mat.ground_horizon_color = Color("#c95458")
	sky_mat.ground_curve = 0.05
	sky_mat.sun_angle_max = 35.0
	sky_mat.sun_curve = 0.12

	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky

	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.tonemap_white = 6.0

	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.15
	env.volumetric_fog_albedo = Color("#ff9b73")
	env.volumetric_fog_emission = Color("#5a2342")
	env.volumetric_fog_emission_energy = 0.08
	env.volumetric_fog_anisotropy = 0.72
	env.volumetric_fog_length = 140.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_sky_affect = 0.45

	env.glow_enabled = true
	env.glow_normalized = false
	env.set_glow_level(0, 0.8)
	env.set_glow_level(1, 0.9)
	env.set_glow_level(2, 0.7)
	env.set_glow_level(4, 0.5)
	env.glow_intensity = 0.65
	env.glow_strength = 1.05
	env.glow_bloom = 0.18
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.15

	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = env
	add_child(we)

func _setup_sun() -> void:
	var sun := DirectionalLight3D.new()
	_sun = sun
	sun.name = "SunLight"
	sun.rotation_degrees = Vector3(-9.0, -140.0, 0.0)
	sun.light_color = Color("#ff9e5e")
	sun.light_energy = 2.4
	sun.shadow_enabled = true
	add_child(sun)

func _setup_camera() -> void:
	var cam := FreeLookCamera.new()
	cam.name = "FreeLookCamera"
	cam.fov = 75.0
	cam.position = Vector3(2.0, 2.4, 24.0)
	cam.rotation_degrees = Vector3(-2.0, 12.0, 0.0)
	add_child(cam)

func _setup_reference_ground() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.11, 0.11, 0.14)
	mat.roughness = 0.35
	mat.metallic = 0.12

	var plane := PlaneMesh.new()
	plane.size = Vector2(200.0, 200.0)

	var ground := MeshInstance3D.new()
	ground.name = "ReferenceGround"
	ground.mesh = plane
	ground.material_override = mat
	add_child(ground)
