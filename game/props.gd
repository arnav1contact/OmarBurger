extends RefCounted


static func food(raw: bool, mystery: bool, burger: bool, burnt := false) -> Node3D:
	var model := Node3D.new()
	var meat := Color("a24b46") if raw else Color("643522")
	if mystery:
		meat = Color("a0be4c") if raw else Color("727938")
	if burnt:
		meat = Color("272027")
	if burger:
		_layer(model, 0.02, 0.22, 0.09, Color("e5974d"))
		_layer(model, 0.10, 0.18, 0.025, Color("83aa3b"))
		_layer(model, 0.155, 0.20, 0.10, Color("ffb865"))
	_layer(model, 0.07 if burger else 0.025, 0.205, 0.06, meat)
	return model


static func spatula() -> Node3D:
	var model := Node3D.new()
	_box(model, Vector3(0, 0, 0.06), Vector3(0.055, 0.055, 0.24), Color("be4e38"))
	_box(model, Vector3(0, 0, -0.13), Vector3(0.16, 0.024, 0.15), Color("bdc2be"))
	return model


static func _layer(root: Node3D, height: float, radius: float, depth: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.radial_segments = 12
	_piece(root, mesh, Vector3.UP * height, color)


static func _box(root: Node3D, at: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_piece(root, mesh, at, color)


static func _piece(root: Node3D, mesh: Mesh, at: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	root.add_child(instance)
