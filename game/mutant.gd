extends CharacterBody3D

enum Kind { SKITTER, JAWBREAKER, SLOPWICH, BUNSHEE, STACK_ATTACK, SEAR_SCREAM, PICKLEBACK, CHEDDAR_WRECKER }
const NAMES := ["McSkitter", "The Jawbreaker", "Slopwich", "The Bunshee", "Stack Attack", "Sear-Scream", "Pickleback", "Cheddar Wrecker"]
const SPEEDS := [2.6, 1.75, 2.15, 3.0, 1.73, 3.3, 2.63, 1.85]
const HITS := [3, 5, 4, 2, 6, 2, 3, 5]
const BITE_DELAYS := [1.1, 1.55, 0.95, 0.78, 1.30, 0.81, 0.94, 1.23]
const COUNTER_END_CLEARANCE := 3.85

var kind := 0
var snapshot_position: Vector3
var visuals := Node3D.new()
var jaw := Node3D.new()
var legs: Array[Node3D] = []
var animation_time := 0.0
var bite_pose := 0.0
var hurt_pose := 0.0
var bite_warning: Label3D


func setup(point: Vector3, variant: int) -> void:
	kind = clampi(variant, 0, NAMES.size() - 1)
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
	add_child(visuals)
	visuals.add_child(jaw)
	match kind:
		Kind.SKITTER:
			_skitter()
		Kind.JAWBREAKER:
			_jawbreaker()
		Kind.SLOPWICH:
			_slopwich()
		Kind.BUNSHEE:
			_bunshee()
		Kind.STACK_ATTACK:
			_stack_attack()
		Kind.SEAR_SCREAM:
			_sear_scream()
		Kind.PICKLEBACK:
			_pickleback()
		Kind.CHEDDAR_WRECKER:
			_cheddar_wrecker()


func _skitter() -> void:
	_stack(Color("e09647"), Color("5b2925"), Color("9ab348"), 1.0)
	for x in [-0.29, -0.10, 0.10, 0.29]:
		_eye(Vector3(x, 0.73 + absf(x) * 0.12, 0.42), 0.095 + absf(x) * 0.08, Color("e5ff8b"), x * 0.45)
	_fangs(4, 0.39, 0.47, 0.105)
	for side in [-1, 1]:
		for z in [-0.36, -0.12, 0.12, 0.36]:
			_limb(Vector3(side * 0.39, 0.37, z), side, 1.0, Color("342330"))


func _jawbreaker() -> void:
	_stack(Color("c76b39"), Color("351918"), Color("b64a48"), 1.29)
	_piece(Vector3(0, 0.53, 0.42), Vector3(0.57, 0.17, 0.23), Color("28151e"))
	_fangs(7, 0.52, 0.63, 0.18)
	for side in [-1, 1]:
		_eye(Vector3(side * 0.35, 0.92 + side * 0.045, 0.52), 0.158, Color("ffae7a"), -side * 0.6)
		var eyebrow := _piece(Vector3(side * 0.35, 1.09, 0.56), Vector3(0.22, 0.045, 0.12), Color("53272e"), jaw)
		eyebrow.rotation.z = side * 0.29
		_limb(Vector3(side * 0.63, 0.48, -0.05), side, 1.43, Color("582c35"))
		_limb(Vector3(side * 0.58, 0.42, 0.29), side, 1.18, Color("582c35"))


func _slopwich() -> void:
	_stack(Color("97a658"), Color("374635"), Color("c6f55d"), 1.12)
	_eye(Vector3(-0.2, 0.82, 0.46), 0.21, Color("d8f875"), 0.55)
	_eye(Vector3(0.31, 0.74, 0.46), 0.095, Color("dcffa4"), 0.0)
	_fangs(3, 0.44, 0.58, 0.13)
	for index in range(8):
		var angle := TAU * index / 8.0
		var outline := Vector3(cos(angle), 0, sin(angle))
		var drip := _piece(outline * 0.53 + Vector3.UP * (0.23 + index % 3 * 0.10),
			Vector3(0.12, 0.17 + index % 4 * 0.028, 0.12), Color("a7d249"), visuals, true)
		legs.append(drip)


func _bunshee() -> void:
	_stack(Color("c1c0ba"), Color("514163"), Color("8d6da3"), 0.92)
	_eye(Vector3(-0.22, 0.74, 0.39), 0.15, Color("c7a0ff"), -0.65)
	_eye(Vector3(0.23, 0.81, 0.39), 0.10, Color("fbcedb"), 0.65)
	_fangs(4, 0.42, 0.47, 0.17)
	for side in [-1, 1]:
		for index in range(3):
			var wisp := _piece(Vector3(side * (0.30 + 0.16 * index), 0.12 - index * 0.10, -0.16 + index * 0.14),
				Vector3(0.115, 0.3 - index * 0.045, 0.1), Color("927dc1"), visuals, true)
			wisp.rotation.z = side * -0.35
			legs.append(wisp)


func _stack_attack() -> void:
	_stack(Color("ba7642"), Color("472a24"), Color("d2a646"), 1.08)
	for row in range(3):
		var y := 0.79 + row * 0.20
		_piece(Vector3(0, y, 0), Vector3(0.49 - row * 0.045, 0.12, 0.39), Color("542e27"), jaw)
		_piece(Vector3(0, y + 0.089, 0), Vector3(0.47 - row * 0.042, 0.045, 0.39), Color("f6bf59"), jaw)
	_piece(Vector3(0, 1.41, 0), Vector3(0.43, 0.18, 0.38), Color("d7924c"), jaw)
	_eye(Vector3(-0.18, 1.33, 0.34), 0.117, Color("ffeb9c"), -0.45)
	_eye(Vector3(0.175, 1.39, 0.34), 0.104, Color("ffeb9c"), 0.38)
	_fangs(6, 0.49, 0.48, 0.12)
	for side in [-1, 1]:
		var foot := _piece(Vector3(side * 0.34, 0.18, 0.10), Vector3(0.29, 0.17, 0.27), Color("ab6844"))
		legs.append(foot)
		_limb(Vector3(side * 0.39, 0.93, -0.03), side, 0.75, Color("775135"))


func _sear_scream() -> void:
	_stack(Color("392b33"), Color("3f2729"), Color("af4a2e"), 0.94)
	_piece(Vector3(0, 0.45, 0.42), Vector3(0.36, 0.12, 0.11), Color("b14421"), jaw, true)
	_eye(Vector3(-0.20, 0.75, 0.40), 0.102, Color("ff9851"), 0.3)
	_eye(Vector3(0.20, 0.78, 0.40), 0.124, Color("ff5c38"), -0.45)
	_fangs(5, 0.41, 0.49, 0.17)
	for side in [-1, 1]:
		_limb(Vector3(side * 0.37, 0.31, 0.18), side, 0.92, Color("483037"))
		_limb(Vector3(side * 0.33, 0.31, -0.23), side, 0.76, Color("483037"))
		_piece(Vector3(side * 0.27, 0.97, -0.19), Vector3(0.072, 0.125, 0.057), Color("c86438"), jaw, true).rotation.z = side * 0.42


func _pickleback() -> void:
	_stack(Color("b58b4c"), Color("33452b"), Color("8ea540"), 0.99)
	_eye(Vector3(-0.03, 0.84, 0.37), 0.20, Color("deed87"), 0.58)
	_fangs(4, 0.42, 0.48, 0.15)
	for index in range(5):
		var x := (index - 2) * 0.16
		var shard := _piece(Vector3(x, 0.87 - absf(x) * 0.29, -0.19),
			Vector3(0.080, 0.25, 0.105), Color("5d943e"), jaw)
		shard.rotation.z = x * -1.22
		shard.rotation.x = -0.45
	for side in [-1, 1]:
		_limb(Vector3(side * 0.34, 0.34, -0.19), side, 1.22, Color("54613b"))
		_limb(Vector3(side * 0.34, 0.31, 0.19), side, 0.87, Color("54613b"))


func _cheddar_wrecker() -> void:
	_stack(Color("df963d"), Color("62402d"), Color("fcb133"), 1.12)
	var cheese := BoxMesh.new()
	cheese.size = Vector3(1.12, 0.12, 0.78)
	var visor := _mesh(cheese, Vector3(0, 0.71, 0.07), Color("e8a538"), jaw, false)
	visor.rotation.y = 0.17
	_eye(Vector3(-0.23, 0.82, 0.455), 0.124, Color("ffdd8f"), -0.42)
	_eye(Vector3(0.23, 0.81, 0.46), 0.109, Color("ffdd8f"), 0.42)
	_fangs(5, 0.48, 0.51, 0.14)
	for side in [-1, 1]:
		var fist := _piece(Vector3(side * 0.63, 0.52, 0.22), Vector3(0.26, 0.24, 0.26), Color("d78737"))
		legs.append(fist)
		_limb(Vector3(side * 0.39, 0.34, -0.12), side, 0.80, Color("8d6437"))


func _stack(bun: Color, meat: Color, topping: Color, size: float) -> void:
	_piece(Vector3(0, 0.27, 0) * size, Vector3(0.52, 0.15, 0.42) * size, bun.darkened(0.19))
	_piece(Vector3(0, 0.44, 0) * size, Vector3(0.54, 0.105, 0.43) * size, meat)
	_piece(Vector3(0, 0.50, 0) * size, Vector3(0.55, 0.055, 0.46) * size, topping, jaw)
	_piece(Vector3(0, 0.65, 0) * size, Vector3(0.51, 0.235, 0.42) * size, bun, jaw)
	for index in range(7):
		var angle := TAU * index / 7.0
		var seed := _piece(Vector3(cos(angle) * 0.29, 0.85, sin(angle) * 0.24) * size,
			Vector3(0.035, 0.012, 0.019) * size, Color("f8d9a4"), jaw)
		seed.rotation.y = angle


func _eye(point: Vector3, size: float, tint: Color, wonk: float) -> void:
	_piece(point, Vector3(size, size * 1.19, size * 0.76), tint, jaw, true)
	_piece(point + Vector3(wonk * size * 0.58, size * -0.08, size * 0.68),
		Vector3(size * 0.43, size * 0.56, size * 0.24), Color("1a1421"), jaw)


func _fangs(count: int, y: float, z: float, height: float) -> void:
	for index in range(count):
		var x := (float(index) / (count - 1) - 0.5) * 0.66
		_fang(Vector3(x, y + 0.1, z - absf(x) * 0.25), height * (1.0 + index % 2 * 0.43), true)
		if index % 2 == 0:
			_fang(Vector3(x + 0.025, y - 0.03, z - absf(x) * 0.25), height * 0.84, false)


func _fang(point: Vector3, height: float, upper: bool) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.034
	mesh.height = height
	mesh.radial_segments = 6
	var tooth := _mesh(mesh, point, Color("fff0bd"), jaw if upper else visuals, false)
	tooth.rotation.z = PI if upper else 0.0


func _limb(point: Vector3, side: int, length: float, tint: Color) -> void:
	var joint := Node3D.new()
	joint.rotation.z = -side * 0.42
	joint.position = point
	visuals.add_child(joint)
	_piece(Vector3(side * 0.18, 0.13, 0) * length, Vector3(0.27, 0.055, 0.074) * length, tint, joint).rotation.z = side * 0.32
	_piece(Vector3(side * 0.38, -0.02, 0.008) * length, Vector3(0.075, 0.24, 0.055) * length, tint, joint).rotation.z = side * 0.4
	legs.append(joint)


func animate(delta: float, winding_up := false, counter_open := false) -> void:
	var cue_visible := winding_up or counter_open
	if cue_visible and bite_warning == null:
		bite_warning = Label3D.new()
		bite_warning.outline_size = 16
		bite_warning.pixel_size = 0.004
		bite_warning.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		bite_warning.position.y = 1.5
		add_child(bite_warning)
	if bite_warning != null:
		bite_warning.visible = cue_visible
		if cue_visible:
			var cue := "!" if winding_up else "COUNTER"
			if bite_warning.text != cue:
				bite_warning.text = cue
				bite_warning.font_size = 96 if winding_up else 48
				bite_warning.modulate = Color("ffdb76") if winding_up else Color("b6ef54")
	animation_time += delta
	bite_pose = maxf(0.0, bite_pose - delta)
	hurt_pose = maxf(0.0, hurt_pose - delta)
	var snap := sin(bite_pose / 0.28 * PI) if bite_pose > 0.0 else 0.0
	var float_height := 0.39 if kind == Kind.BUNSHEE else 0.0
	var twitch := sin(animation_time * (20.0 if kind == Kind.SKITTER else 9.0))
	var windup := 1.0 if winding_up else 0.0
	visuals.position = Vector3(twitch * hurt_pose, float_height + absf(twitch) * 0.052 + snap * 0.18, snap * 0.21 - windup * 0.12)
	jaw.position.y = 0.022 + sin(animation_time * 12.0) * 0.032 + snap * 0.18 - windup * 0.13
	for index in range(legs.size()):
		legs[index].rotation.x = sin(animation_time * (19.0 if kind == Kind.SKITTER else 8.0) + index * 1.7) * 0.36


func chase(target: Vector3, speed: float) -> void:
	var goal := target
	var from_lane := _rear_lane(position.x)
	var to_lane := _rear_lane(target.x)
	var same_counter_end := (minf(position.x, target.x) >= COUNTER_END_CLEARANCE
		or maxf(position.x, target.x) <= -COUNTER_END_CLEARANCE)
	if position.z >= 5.88 and (target.z < 5.88 or from_lane != to_lane):
		goal = Vector3(from_lane, 0, position.z if position.z > 6.35 and absf(position.x - from_lane) > 0.52 else 5.45)
	elif target.z > 6.15 and position.z > 0.1 and position.z < 6.35:
		goal = Vector3(to_lane, 0, 5.45 if absf(position.x - to_lane) > 0.55 else 6.45)
	elif not same_counter_end:
		# Choose the counter end with less sideways travel for both legs of the chase.
		if (position.z > -1.0) != (target.z > -1.0) and absf(position.x) < 4.05:
			var side := 1.0 if position.x + target.x >= 0.0 else -1.0
			goal = Vector3(side * 4.35, 0.0, 0.0 if position.z > -1.0 else -2.0)
		elif absf(position.x) >= 4.05 and absf(position.z + 1.0) < 0.95 and absf(target.x) < 4.05:
			goal.x = 4.35 if position.x >= 0.0 else -4.35
			goal.z = 0.0 if target.z > -1.0 else -2.0
	var direction := (Vector3(goal.x, 0.0, goal.z) - position).normalized()
	velocity = direction * speed
	move_and_slide()
	if velocity.length_squared() > 0.01:
		rotation.y = atan2(velocity.x, velocity.z)


func _rear_lane(x: float) -> float:
	return -4.65 if x < -2.325 else (4.65 if x > 2.325 else 0.0)


func _piece(offset: Vector3, size: Vector3, tint: Color, parent: Node3D = null, glow := false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	var instance := _mesh(mesh, offset, tint, visuals if parent == null else parent, glow)
	instance.scale = size * 2.0
	return instance


func _mesh(mesh: Mesh, offset: Vector3, tint: Color, parent: Node3D, glow: bool) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	if glow:
		material.emission_enabled = true
		material.emission = tint
		material.emission_energy_multiplier = 0.40
	instance.mesh = mesh
	instance.material_override = material
	instance.position = offset
	parent.add_child(instance)
	return instance
