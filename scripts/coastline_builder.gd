class_name CoastlineBuilder
extends RefCounted

const OCEAN_SHADER := preload("res://shaders/ocean_waves.gdshader")

static func build(road_length : float) -> Node3D:
	var root := Node3D.new()
	root.name = "CoastLine"

	_add_road(root, road_length)
	_add_sidewalks(root, road_length)
	_add_beach(root, road_length)
	_add_ocean(root, road_length)

	return root

static func _add_road(parent : Node3D, road_length) -> void:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.045

	var rough_tex := NoiseTexture2D.new()
	rough_tex.width = 512
	rough_tex.height = 512
	rough_tex.seamless = true
	rough_tex.noise = noise

	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.11, 0.11, 0.14)
	road_mat.roughness = 0.55
	road_mat.roughness_texture = rough_tex
	road_mat.metallic = 0.12
	road_mat.uv1_scale = Vector3(4.0, 32.0, 1.0)

	var road := _make_plane(Vector2(14.0, road_length), road_mat)
	road.name = "OceanDriverRoad"
	road.position = Vector3(0.0, 0.02, 0.0)
	parent.add_child(road)

	var line_mat := StandardMaterial3D.new()
	line_mat.albedo_color = Color(0.92, 0.72, 0.18)
	line_mat.roughness = 0.45

	for offset_x in [-0.14, 0.14]:
		var stripe := _make_plane(Vector2(0.11, road_length), line_mat)
		stripe.position = Vector3(offset_x, 0.026, 0.0)
		parent.add_child(stripe)

static func _add_sidewalks(parent : Node3D, road_length : float) -> void:
	var sidewalk_mat = StandardMaterial3D.new()
	sidewalk_mat.albedo_color = Color(0.68, 0.64, 0.60)
	sidewalk_mat.roughness = 0.85

	var west_walk := _make_plane(Vector2(10.0, road_length), sidewalk_mat)
	west_walk.name = "WestSideWalk"
	west_walk.position = Vector3(-12.0, 0.08, 0.0)
	parent.add_child(west_walk)

	var boardwalk := _make_plane(Vector2(6.0, road_length), sidewalk_mat)
	boardwalk.name = "EastBoardwalk"
	boardwalk.position = Vector3(10.0, 0.08, 0.0)
	parent.add_child(boardwalk)

static func _add_beach(parent : Node3D, road_length : float) -> void:
	var sand_mat := StandardMaterial3D.new()
	sand_mat.albedo_color = Color(0.86, 0.74, 0.56)
	sand_mat.roughness = 0.95

	var beach := _make_plane(Vector2(30.0, road_length), sand_mat)
	beach.name = "LeonidaBeach"
	beach.position = Vector3(26.0, -0.15, 0.0)
	beach.rotation_degrees = Vector3(0.0, 0.0, -1.8)
	parent.add_child(beach)

static func _add_ocean(parent : Node3D, road_length : float) -> void:
	var ocean_mesh := PlaneMesh.new()
	ocean_mesh.size = Vector2(220.0, road_length + 120.0)
	ocean_mesh.subdivide_width = 128
	ocean_mesh.subdivide_depth = 128

	var ocean_mat := ShaderMaterial.new()
	ocean_mat.shader = OCEAN_SHADER
	ocean_mat.set_shader_parameter("shore_x", 22.0)

	var ocean := MeshInstance3D.new()
	ocean.name = "LeonidaOcean"
	ocean.mesh = ocean_mesh
	ocean.material_override = ocean_mat
	ocean.position = Vector3(128.0, -0.35, 0.0)
	parent.add_child(ocean)

static func _make_plane(size : Vector2, mat : Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = size
	mi.mesh = p
	mi.material_override = mat
	return mi
