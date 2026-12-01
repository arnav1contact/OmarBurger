extends Node3D

var night_lamp: OmniLight3D
var night_elapsed := 0.0


func dress(is_lab: bool) -> void:
	for x in [-4.65, 4.65]:
		_window(x)
		_web(Vector3(x + 0.95, 2.85, -5.76), 0.55)
	_web(Vector3(6.7, 3.12, -5.71), 0.78)
	_web(Vector3(-6.63, 3.08, -5.71), 0.69, -1.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 61233
	for index in range(25):
		var point := Vector3(rng.randf_range(-6.6, 6.6), 0.012, rng.randf_range(-5.6, 5.6))
		var tint := Color("311218") if index % 4 == 0 else Color("202024")
		_stain(point, rng.randf_range(0.13, 0.46), tint, true, rng)
	for index in range(11):
		var point := Vector3(rng.randf_range(-2.7, 2.7), rng.randf_range(0.12, 0.83), -5.876)
		_stain(point, rng.randf_range(0.09, 0.24), Color("271a23"), false, rng)
	for x in [-4.7, 0.0, 4.7]:
		_fixture(Vector3(x, 3.18, -2.95), Color("c4f3bd") if is_lab else Color("efbc82"), 1.24 if is_lab else 0.96)
	var front := _fixture(Vector3(0, 3.18, 2.6), Color("b5dbcb") if is_lab else Color("c95e57"), 1.12 if is_lab else 0.8)
	if not is_lab:
		night_lamp = front
	_label("OMAR'S MUTATION LAB" if is_lab else "OMAR'S BURGER SHACK", Vector3(0, 2.55, -5.72), 0.0043, Color("ffa079"))
	_label("AUTHORIZED PERSONNEL ONLY" if is_lab else "12:00 AM   /   NIGHT SHIFT", Vector3(0, 2.13, -5.72), 0.0024, Color("e4c89b"))
	for side in [-1, 1]:
		_panel(Vector3(side * 6.865, 0.47, 0), Vector3(0.032, 0.92, 11.72), Color("31232a"))
		_panel(Vector3(side * 6.85, 0.97, 0), Vector3(0.065, 0.12, 11.72), Color("593a43"))
	_panel(Vector3(-6.84, 1.92, 1.4), Vector3(0.045, 1.08, 1.76), Color("59404a"))
	_label("OPEN LATE\nLEAVE EARLY", Vector3(-6.805, 1.92, 1.4), 0.0024, Color("e3ae84"), PI * 0.5)
	_panel(Vector3(6.83, 2.52, 2.15), Vector3(0.085, 0.36, 1.0), Color("391f29"))
	_label("EXIT", Vector3(6.765, 2.52, 2.15), 0.0032, Color("e18577"), -PI * 0.5)


func _process(delta: float) -> void:
	if night_lamp:
		night_elapsed += delta
		night_lamp.light_energy = 0.74 + 0.06 * sin(night_elapsed * 2.1) + 0.03 * sin(night_elapsed * 4.2)


func _window(x: float) -> void:
	var center := Vector3(x, 1.95, -6.0)
	var frame := Color("32272b")
	for y in [-0.81, 0.81]:
		_panel(center + Vector3(0, y, 0.04), Vector3(2.36, 0.12, 0.22), frame)
	for dx in [-1.12, 1.12]:
		_panel(center + Vector3(dx, 0, 0.04), Vector3(0.12, 1.64, 0.22), frame)
	_panel(center + Vector3(0, 0, 0.06), Vector3(0.055, 1.52, 0.10), frame)
	_panel(center + Vector3(0, -0.13, 0.06), Vector3(2.14, 0.045, 0.1), frame)
	_panel(center + Vector3(0, -0.85, 0.12), Vector3(2.41, 0.09, 0.34), Color("4a3535"))
	var glass := MeshInstance3D.new()
	var pane := QuadMesh.new()
	pane.size = Vector2(2.15, 1.51)
	var tint := _material(Color(0.34, 0.55, 0.68, 0.16), true)
	tint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.mesh = pane
	glass.material_override = tint
	glass.position = center + Vector3(0, 0, 0.09)
	add_child(glass)
	_panel(center + Vector3(0, 0, -0.96), Vector3(2.78, 2.55, 0.055), Color("152741"), true)
	_panel(center + Vector3(0, -0.61, -0.82), Vector3(2.79, 0.78, 0.045), Color("0b1521"), true)
	_panel(center + Vector3(-0.52 if x > 0 else 0.52, 0.43, -0.82), Vector3(0.32, 0.32, 0.035), Color("a9bed0"), true, true)
	for tree in range(4):
		var tree_x := -1.18 + tree * 0.68
		var shape := PackedVector3Array([center + Vector3(tree_x - 0.25, -0.36, -0.76),
			center + Vector3(tree_x + 0.29, -0.36, -0.76),
			center + Vector3(tree_x, 0.27 - tree % 2 * 0.15, -0.76)])
		_silhouette(shape, Color("0a121b"))
	var chink := Vector3(x + (0.54 if x > 0 else -0.49), 2.10, -5.86)
	var cracks := [Vector2(-0.42, 0.51), Vector2(0.5, 0.38), Vector2(0.46, -0.36), Vector2(-0.55, -0.16), Vector2(-0.16, -0.64)]
	var points := PackedVector3Array()
	for crack: Vector2 in cracks:
		var kink := chink + Vector3(crack.x * 0.37, crack.y * 0.57, 0)
		points.append_array([chink, kink, kink, chink + Vector3(crack.x, crack.y, 0),
			kink, kink + Vector3(crack.x * 0.32 - crack.y * 0.33, crack.y * 0.23 + crack.x * 0.3, 0)])
	_lines(points, Color("8ca5b1"))
	var wash := OmniLight3D.new()
	wash.position = center + Vector3(0, 0.09, 0.46)
	wash.light_color = Color("769fdc")
	wash.light_energy = 0.47
	wash.omni_range = 4.6
	add_child(wash)


func _web(origin: Vector3, radius: float, direction := 1.0) -> void:
	var points := PackedVector3Array()
	var spokes := PackedVector3Array()
	for index in range(7):
		var angle := float(index) / 6.0 * PI * 0.5
		var tip := Vector3(-sin(angle) * radius * direction, -cos(angle) * radius, 0)
		spokes.append(tip)
		points.append_array([origin, origin + tip])
	for fraction: float in [0.23, 0.43, 0.66, 0.91]:
		for index in range(spokes.size() - 1):
			var a := origin + spokes[index] * fraction
			var b := origin + spokes[index + 1] * fraction
			var sag := origin.lerp((a + b) * 0.5, 0.86)
			points.append_array([a, sag, sag, b])
	_lines(points, Color("9b8b8c"))


func _stain(origin: Vector3, radius: float, tint: Color, floor: bool, rng: RandomNumberGenerator) -> void:
	var outline := PackedVector3Array()
	for index in range(11):
		var angle := TAU * index / 11.0
		var offset := Vector2.from_angle(angle) * radius * rng.randf_range(0.4, 1.05)
		outline.append(origin + (Vector3(offset.x, 0, offset.y * 0.64) if floor else Vector3(offset.x * 0.54, offset.y, 0)))
	var vertices := PackedVector3Array()
	for index in range(outline.size()):
		vertices.append_array([origin, outline[index], outline[(index + 1) % outline.size()]])
	_silhouette(vertices, tint)


func _fixture(at: Vector3, tint: Color, energy: float) -> OmniLight3D:
	_panel(at + Vector3.UP * 0.05, Vector3(1.45, 0.1, 0.42), Color("262125"))
	_panel(at, Vector3(1.25, 0.045, 0.16), tint, true)
	var lamp := OmniLight3D.new()
	lamp.position = at - Vector3.UP * 0.2
	lamp.light_color = tint
	lamp.light_energy = energy
	lamp.omni_range = 7.7
	lamp.omni_attenuation = 1.25
	add_child(lamp)
	return lamp


func _label(title: String, point: Vector3, pixels: float, tint: Color, yaw := 0.0) -> void:
	var label := Label3D.new()
	label.position = point
	label.text = title
	label.font_size = 74
	label.outline_size = 6
	label.pixel_size = pixels
	label.modulate = tint
	label.rotation.y = yaw
	add_child(label)


func _panel(at: Vector3, size: Vector3, tint: Color, glow := false, round := false) -> void:
	var instance := MeshInstance3D.new()
	if round:
		instance.mesh = SphereMesh.new()
		instance.scale = size
	else:
		var box := BoxMesh.new()
		box.size = size
		instance.mesh = box
	instance.material_override = _material(tint, glow)
	instance.position = at
	add_child(instance)


func _silhouette(vertices: PackedVector3Array, tint: Color) -> void:
	_surface(Mesh.PRIMITIVE_TRIANGLES, vertices, tint)


func _lines(vertices: PackedVector3Array, tint: Color) -> void:
	_surface(Mesh.PRIMITIVE_LINES, vertices, tint)


func _surface(primitive: Mesh.PrimitiveType, vertices: PackedVector3Array, tint: Color) -> void:
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(primitive, _material(tint, true))
	for vertex in vertices:
		mesh.surface_add_vertex(vertex)
	mesh.surface_end()
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	add_child(instance)


func _material(tint: Color, glow: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	if glow:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return material
