extends Node3D

const Profiles = preload("res://game/crew_profiles.gd")

var shirt := StandardMaterial3D.new()
var pants := StandardMaterial3D.new()
var skin := StandardMaterial3D.new()
var headgear := Node3D.new()
var will_details := Node3D.new()
var propeller: Node3D
var current_accessory := -1
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var will_legs: Array[Node3D] = []
var stride := 0.0
var walk_strength := 0.0


func build() -> void:
	_capsule(Vector3(0, 0.96, 0), 0.34, 0.69, shirt)
	_sphere(Vector3(0, 0.62, 0), Vector3(0.53, 0.31, 0.42), pants)
	var rubber := _paint(Color("2b252c"))
	var eyes := _paint(Color("fcf0d2"))
	var pupils := _paint(Color("291c2b"))
	for side in [-1, 1]:
		var leg := Node3D.new()
		leg.position = Vector3(side * 0.15, 0.60, 0)
		add_child(leg)
		legs.append(leg)
		_capsule(Vector3(0, -0.23, 0), 0.127, 0.54, pants, leg)
		_sphere(Vector3(0, -0.495, 0.075), Vector3(0.27, 0.20, 0.37), rubber, leg)
		var details := Node3D.new()
		details.position = -leg.position
		leg.add_child(details)
		will_legs.append(details)
		var arm := Node3D.new()
		arm.position = Vector3(side * 0.33, 1.12, 0)
		add_child(arm)
		arms.append(arm)
		var sleeve := _capsule(Vector3(side * 0.01, -0.15, 0), 0.105, 0.39, shirt, arm)
		sleeve.rotation.z = side * -0.23
		_sphere(Vector3(side * 0.06, -0.39, 0.015), Vector3(0.18, 0.23, 0.18), skin, arm)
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


func walk(distance: float, pace: float, delta: float) -> void:
	var amount := clampf(distance / (pace * delta), 0.0, 1.0)
	walk_strength = move_toward(walk_strength, amount, delta * 8.0)
	stride = fposmod(stride + minf(distance, pace * delta) * 6.0, TAU)
	var step := sin(stride) * walk_strength
	for index in range(legs.size()):
		var swing := step if index == 0 else -step
		legs[index].rotation.x = swing * 0.88
		arms[index].rotation.x = -swing * 0.67
	rotation.z = step * 0.11


func apply(look: Dictionary) -> void:
	shirt.albedo_color = Profiles.color_for("shirt", look.shirt)
	pants.albedo_color = Profiles.color_for("pants", look.pants)
	skin.albedo_color = Profiles.color_for("skin", look.skin)
	will_details.visible = look.pants == "will"
	for details in will_legs:
		details.visible = will_details.visible
	var accessory: int = look.accessory
	if accessory == current_accessory:
		return
	current_accessory = accessory
	propeller = null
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
		6:
			_aviators()
		7:
			_booger()
		8:
			_propeller_cap()
	set_process(propeller != null)


func _process(delta: float) -> void:
	if propeller:
		propeller.rotation.y += delta * 12.0


func _build_will_details() -> void:
	var crease := _paint(Color("2e4161"))
	_box(Vector3(-0.15, 0.33, 0.127), Vector3(0.012, 0.36, 0.005), crease, will_legs[0])
	_box(Vector3(0.15, 0.33, 0.127), Vector3(0.012, 0.36, 0.005), crease, will_legs[1])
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
	material.emission = Color("483307")
	material.emission_energy_multiplier = 0.035
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	for index in range(outline.size()):
		var a := outline[index]
		var b := outline[(index + 1) % outline.size()]
		var inner := Color("be9e36")
		var damp := Color("383724")
		var fabric := Color("18253b")
		_stain_vertex(mesh, center, Color("e1c554"), hips)
		_stain_vertex(mesh, center + a * 0.55, inner, hips)
		_stain_vertex(mesh, center + b * 0.55, inner, hips)
		for ring in [0.55, 0.94]:
			var outside: float = 0.94 if ring == 0.55 else 1.25
			var inside_color := inner if ring == 0.55 else damp
			var outside_color := damp if ring == 0.55 else fabric
			_stain_vertex(mesh, center + a * ring, inside_color, hips)
			_stain_vertex(mesh, center + a * outside, outside_color, hips)
			_stain_vertex(mesh, center + b * outside, outside_color, hips)
			_stain_vertex(mesh, center + a * ring, inside_color, hips)
			_stain_vertex(mesh, center + b * outside, outside_color, hips)
			_stain_vertex(mesh, center + b * ring, inside_color, hips)
	mesh.surface_end()
	_mesh(mesh, Vector3.ZERO, material, will_details if hips else will_legs[1])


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


func _aviators() -> void:
	var gold := _paint(Color("e8b552"))
	gold.metallic = 0.38
	gold.roughness = 0.23
	var lens := _paint(Color("76c8ed"))
	lens.metallic = 0.22
	lens.roughness = 0.14
	var glint := _paint(Color("e0f7ff"))
	glint.emission_enabled = true
	glint.emission = Color("9edcff")
	glint.emission_energy_multiplier = 0.26
	for side in [-1, 1]:
		var point := Vector3(side * 0.118, 1.486, 0.313)
		_sphere(point, Vector3(0.216, 0.162, 0.063), gold, headgear).rotation.z = side * 0.18
		_sphere(point + Vector3(0, 0.002, 0.021), Vector3(0.184, 0.132, 0.035), lens, headgear).rotation.z = side * 0.18
		_box(point + Vector3(-0.023, 0.036, 0.038), Vector3(0.066, 0.015, 0.011), glint, headgear).rotation.z = 0.27
		_box(Vector3(side * 0.224, 1.517, 0.20), Vector3(0.018, 0.017, 0.23), gold, headgear)
	_box(Vector3(0, 1.53, 0.325), Vector3(0.073, 0.014, 0.017), gold, headgear)


func _booger() -> void:
	var goo := _paint(Color("7aaa38"))
	goo.roughness = 0.21
	_sphere(Vector3(0.027, 1.351, 0.296), Vector3(0.049, 0.063, 0.037), goo, headgear)
	_sphere(Vector3(0.039, 1.317, 0.296), Vector3(0.035, 0.078, 0.034), goo, headgear).rotation.z = 0.22
	_sphere(Vector3(0.03, 1.342, 0.313), Vector3(0.013, 0.018, 0.009), _paint(Color("d2e98c")), headgear)


func _propeller_cap() -> void:
	var blue := _paint(Color("2768b2"))
	var yellow := _paint(Color("f7c541"))
	var white := _paint(Color("fff6e7"))
	_sphere(Vector3(0, 1.665, 0), Vector3(0.57, 0.31, 0.55), blue, headgear)
	_sphere(Vector3(0, 1.672, 0.172), Vector3(0.41, 0.24, 0.25), yellow, headgear)
	_sphere(Vector3(0, 1.588, 0.283), Vector3(0.43, 0.042, 0.32), blue, headgear)
	_tube(Vector3(0, 1.846, 0), 0.026, 0.11, yellow, headgear)
	propeller = Node3D.new()
	propeller.position.y = 1.913
	headgear.add_child(propeller)
	for side in [-1, 1]:
		_sphere(Vector3(side * 0.142, 0, 0), Vector3(0.29, 0.025, 0.080), white, propeller)
	_sphere(Vector3.ZERO, Vector3(0.067, 0.061, 0.067), yellow, propeller)


func _capsule(point: Vector3, radius: float, height: float, material: StandardMaterial3D,
		parent: Node3D = null) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 5
	return _mesh(mesh, point, material, self if parent == null else parent)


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
