extends CharacterBody3D

var snapshot_position: Vector3


func setup(point: Vector3) -> void:
	position = point
	snapshot_position = point
	collision_layer = 0
	collision_mask = 1
	var shape := SphereShape3D.new()
	shape.radius = 0.37
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.38
	add_child(collider)
	_piece(Vector3(0, 0.30, 0), Vector3(0.56, 0.13, 0.47), Color("d58b48"))
	_piece(Vector3(0, 0.45, 0), Vector3(0.60, 0.11, 0.50), Color("533024"))
	_piece(Vector3(0, 0.52, 0), Vector3(0.59, 0.045, 0.50), Color("80c841"))
	_piece(Vector3(0, 0.66, 0), Vector3(0.55, 0.22, 0.46), Color("ffb257"))
	for side in [-1, 1]:
		_piece(Vector3(side * 0.23, 0.76, 0.37), Vector3(0.13, 0.16, 0.10), Color("fff4d9"))
		_piece(Vector3(side * 0.23, 0.77, 0.45), Vector3(0.055, 0.078, 0.045), Color("262027"))
		for z in [-0.25, 0, 0.25]:
			var leg := _piece(Vector3(side * 0.44, 0.27, z), Vector3(0.31, 0.065, 0.075), Color("763f33"))
			leg.rotation.z = -side * 0.55


func chase(target: Vector3, speed: float) -> void:
	var goal := target
	# Circle the center counter instead of walking into it.
	if (position.z > -1.0) != (target.z > -1.0) and absf(position.x) < 4.05:
		var side := 1.0 if position.x >= 0.0 else -1.0
		goal = Vector3(side * 4.35, 0.0, 0.0 if position.z > -1.0 else -2.0)
	elif absf(position.x) >= 4.05 and absf(position.z + 1.0) < 0.95 and absf(target.x) < 4.05:
		goal.x = 4.35 if position.x >= 0.0 else -4.35
		goal.z = 0.0 if target.z > -1.0 else -2.0
	var direction := (Vector3(goal.x, 0.0, goal.z) - position).normalized()
	velocity = direction * speed
	move_and_slide()
	if velocity.length_squared() > 0.01:
		rotation.y = atan2(velocity.x, velocity.z)


func _piece(offset: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	instance.mesh = mesh
	instance.material_override = material
	instance.position = offset
	instance.scale = size * 2.0
	add_child(instance)
	return instance
