extends Node3D

const Profiles = preload("res://game/crew_profiles.gd")

var shirt := StandardMaterial3D.new()
var pants := StandardMaterial3D.new()
var skin := StandardMaterial3D.new()
var headgear := Node3D.new()
var will_details := Node3D.new()
var current_accessory := -1


func build() -> void:
	_capsule(Vector3(0, 0.96, 0), 0.34, 0.69, shirt)
	_sphere(Vector3(0, 0.62, 0), Vector3(0.53, 0.31, 0.42), pants)
	var rubber := _paint(Color("2b252c"))
	var eyes := _paint(Color("fcf0d2"))
	var pupils := _paint(Color("291c2b"))
	for side in [-1, 1]:
		_capsule(Vector3(side * 0.15, 0.37, 0), 0.127, 0.54, pants)
		_sphere(Vector3(side * 0.15, 0.105, 0.075), Vector3(0.27, 0.20, 0.37), rubber)
		var sleeve := _capsule(Vector3(side * 0.34, 0.97, 0), 0.105, 0.39, shirt)
		sleeve.rotation.z = side * -0.23
		_sphere(Vector3(side * 0.39, 0.73, 0.015), Vector3(0.18, 0.23, 0.18), skin)
		_sphere(Vector3(side * 0.25, 1.42, 0), Vector3(0.15, 0.24, 0.17), skin)
	_sphere(Vector3(0, 1.43, 0), Vector3(0.54, 0.54, 0.54), skin)
	for side in [-1, 1]:
		_sphere(Vector3(side * 0.104, 1.49, 0.242), Vector3(0.138, 0.145, 0.085), eyes)
		_sphere(Vector3(side * 0.091, 1.49, 0.283), Vector3(0.060, 0.075, 0.035), pupils)
	_sphere(Vector3(0, 1.40, 0.258), Vector3(0.11, 0.105, 0.11), skin)
	_box(Vector3(0, 1.31, 0.232), Vector3(0.105, 0.022, 0.028), pupils, self)
	add_child(headgear)
	add_child(will_details)
	_build_will_details()
	apply(Profiles.defaults())


func apply(look: Dictionary) -> void:
	shirt.albedo_color = look.shirt
	pants.albedo_color = look.pants
	skin.albedo_color = look.skin
	will_details.visible = look.will_pants
	var accessory: int = look.accessory
	if accessory == current_accessory:
		return
	current_accessory = accessory
	for part in headgear.get_children():
		headgear.remove_child(part)
		part.queue_free()
	match accessory:
		1:
			_chef_hat()
		2, 4:
			_glasses(accessory == 4)
		3:
			_crown()
		5:
			_fry_hat()


func _build_will_details() -> void:
	var crease := _paint(Color("2e4161"))
	for side in [-1, 1]:
		_box(Vector3(side * 0.15, 0.33, 0.127), Vector3(0.012, 0.36, 0.005), crease, will_details)
	_stain(Vector2(0.04, 0.61), [Vector2(-0.13, 0.02), Vector2(-0.091, 0.091), Vector2(-0.025, 0.105),
		Vector2(0.034, 0.076), Vector2(0.107, 0.064), Vector2(0.15, -0.024), Vector2(0.088, -0.075),
		Vector2(0.047, -0.091), Vector2(-0.03, -0.075), Vector2(-0.085, -0.043)], true)
	_stain(Vector2(0.12, 0.465), [Vector2(-0.08, 0.054), Vector2(-0.002, 0.083), Vector2(0.069, 0.073),
		Vector2(0.101, 0.009), Vector2(0.071, -0.05), Vector2(0.056, -0.105), Vector2(0.026, -0.144),
		Vector2(0.008, -0.076), Vector2(-0.046, -0.049), Vector2(-0.062, -0.004)], false)


func _stain(center: Vector2, outline: Array[Vector2], hips: bool) -> void:
	var material := _paint(Color.WHITE)
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.emission_enabled = true
	material.emission = Color("7c5910")
	material.emission_energy_multiplier = 0.13
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	for index in range(outline.size()):
		var edge := center + outline[index]
		var next := center + outline[(index + 1) % outline.size()]
		_stain_vertex(mesh, center, Color("f4d536"), hips)
		_stain_vertex(mesh, edge, Color("af811e"), hips)
		_stain_vertex(mesh, next, Color("af811e"), hips)
	mesh.surface_end()
	_mesh(mesh, Vector3.ZERO, material, will_details)


func _stain_vertex(mesh: ImmediateMesh, point: Vector2, tint: Color, hips: bool) -> void:
	var lateral := point.x / 0.265 if hips else (point.x - 0.15) / 0.127
	var vertical := (point.y - 0.62) / 0.155 if hips else maxf(0.0, point.y - 0.513) / 0.127
	var surface := sqrt(maxf(0.0, 1.0 - lateral * lateral - vertical * vertical))
	mesh.surface_set_color(tint)
	mesh.surface_set_normal(Vector3.BACK)
	mesh.surface_add_vertex(Vector3(point.x, point.y, 0.012 + surface * (0.21 if hips else 0.127)))


func _chef_hat() -> void:
	var cloth := _paint(Color("fff1d4"))
	_tube(Vector3(0, 1.67, 0), 0.245, 0.13, cloth, headgear)
	for x in [-0.15, 0.0, 0.15]:
		_sphere(Vector3(x, 1.82, 0), Vector3(0.30, 0.34, 0.44), cloth, headgear)


func _glasses(dark: bool) -> void:
	var frame := _paint(Color("292331") if dark else Color("5d3b33"))
	for side in [-1, 1]:
		var point := Vector3(side * 0.108, 1.488, 0.303)
		if dark:
			_box(point, Vector3(0.182, 0.137, 0.036), frame, headgear)
			_box(point + Vector3(-0.026, 0.037, 0.019), Vector3(0.056, 0.017, 0.012), _paint(Color("738494")), headgear)
		else:
			for vertical in [-1, 1]:
				_box(point + Vector3(0, vertical * 0.065, 0), Vector3(0.180, 0.020, 0.027), frame, headgear)
				_box(point + Vector3(vertical * 0.080, 0, 0), Vector3(0.020, 0.130, 0.027), frame, headgear)
		_box(Vector3(side * 0.214, 1.503, 0.155), Vector3(0.035, 0.029, 0.28), frame, headgear)
	_box(Vector3(0, 1.504, 0.316), Vector3(0.069, 0.021, 0.022), frame, headgear)


func _crown() -> void:
	var gold := _paint(Color("e8ad47"))
	var red := _paint(Color("a4384e"))
	_tube(Vector3(0, 1.697, 0), 0.270, 0.11, gold, headgear)
	for index in range(8):
		var angle := TAU * index / 8.0
		var point := Vector3(sin(angle) * 0.245, 1.81, cos(angle) * 0.245)
		var spike := CylinderMesh.new()
		spike.radial_segments = 4
		spike.top_radius = 0.0
		spike.bottom_radius = 0.119
		spike.height = 0.17
		_mesh(spike, point, gold, headgear).rotation.y = angle
	_tube(Vector3(0, 1.653, 0), 0.275, 0.025, red, headgear)
	_sphere(Vector3(0, 1.71, 0.273), Vector3(0.105, 0.084, 0.035), red, headgear)


func _fry_hat() -> void:
	var carton := _paint(Color("bd3b51"))
	var fries := _paint(Color("f9c970"))
	_box(Vector3(0, 1.71, 0), Vector3(0.42, 0.24, 0.31), carton, headgear)
	for index in range(5):
		var fry := _box(Vector3(-0.16 + index * 0.08, 1.88 + index % 2 * 0.035, 0),
			Vector3(0.068, 0.28, 0.075), fries, headgear)
		fry.rotation.z = (2 - index) * 0.13


func _capsule(point: Vector3, radius: float, height: float, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 5
	return _mesh(mesh, point, material, self)


func _sphere(point: Vector3, size: Vector3, material: StandardMaterial3D, parent: Node3D = null) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	var part := _mesh(mesh, point, material, self if parent == null else parent)
	part.scale = size
	return part


func _box(point: Vector3, size: Vector3, material: StandardMaterial3D, parent: Node3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(mesh, point, material, parent)


func _tube(point: Vector3, radius: float, height: float, material: StandardMaterial3D, parent: Node3D) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	_mesh(mesh, point, material, parent)


func _mesh(mesh: Mesh, point: Vector3, material: StandardMaterial3D, parent: Node3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = point
	parent.add_child(part)
	return part


func _paint(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	return material
