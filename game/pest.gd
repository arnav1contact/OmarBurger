extends CharacterBody3D

const Props = preload("res://game/props.gd")
enum Kind { RAT, ROACH, CHICKEN }
const NAMES := ["Giant Rat", "Immortal Roach", "Vengeful Chicken"]
const HEALTH := [3, 6, 4]
const SPEED := [2.35, 1.72, 2.95]
const BITE_DELAY := [1.25, 1.55, 1.05]

var kind := 0
var home: Vector3
var target: Vector3
var health := 0
var age := 0.0
var hit_delay := 1.2
var model := Node3D.new()
var legs: Array[Node3D] = []


func setup(type: int, at: Vector3) -> void:
	kind = type
	position = at
	target = at
	home = at
	health = HEALTH[kind]
	collision_layer = 0
	collision_mask = 1
	var shape := CapsuleShape3D.new()
	shape.radius = 0.31
	shape.height = 0.68
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.34
	add_child(collider)
	add_child(model)
	match kind:
		Kind.RAT:
			_rat()
		Kind.ROACH:
			_roach()
		Kind.CHICKEN:
			_chicken()


func hunt(delta: float, players: Dictionary) -> int:
	hit_delay = maxf(0.0, hit_delay - delta)
	var closest := 0
	var gap := 3.5
	var goal := home + Vector3(sin(age * 0.87) * 0.70, 0, cos(age * 0.78) * 0.48)
	for id in players:
		var point: Vector3 = players[id].position
		var distance := position.distance_to(point)
		if point.distance_to(home) < 2.65 and distance < gap and clear_path(point):
			closest = id
			gap = distance
			goal = point
	var bearing := goal - position
	bearing.y = 0.0
	var pace: float = 0.72 if closest == 0 else SPEED[kind]
	var direction := bearing.normalized() if bearing.length() > (0.12 if closest == 0 else 0.76) else Vector3.ZERO
	velocity = Vector3(direction.x * pace, velocity.y - 20.0 * delta, direction.z * pace)
	if bearing.length_squared() > 0.03:
		rotation.y = atan2(bearing.x, bearing.z)
	move_and_slide()
	if closest != 0 and gap < 0.88 and hit_delay <= 0.0:
		hit_delay = BITE_DELAY[kind]
		return closest
	return 0


func clear_path(point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(position + Vector3.UP * 0.44, point + Vector3.UP * 0.44, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func animate(delta: float) -> void:
	age += delta
	model.position.y = absf(sin(age * 12.0)) * (0.05 if kind == Kind.CHICKEN else 0.027)
	for index in range(legs.size()):
		legs[index].rotation.x = sin(age * 15.0 + index * 1.7) * 0.38


func _rat() -> void:
	var fur := Props._pattern("rat_fur")
	var ears := Props._paint(Color("bf7d78"))
	_puff(Vector3(0, 0.38, -0.02), Vector3(0.72, 0.60, 0.91), fur)
	_puff(Vector3(0, 0.39, 0.43), Vector3(0.51, 0.43, 0.49), fur)
	_puff(Vector3(0, 0.30, 0.62), Vector3(0.38, 0.22, 0.26), fur)
	_puff(Vector3(0, 0.32, 0.746), Vector3(0.12, 0.105, 0.105), ears)
	for side in [-1, 1]:
		_puff(Vector3(side * 0.228, 0.65, 0.33), Vector3(0.28, 0.28, 0.11), fur)
		_puff(Vector3(side * 0.229, 0.65, 0.391), Vector3(0.20, 0.20, 0.026), ears)
		_eye(Vector3(side * 0.164, 0.479, 0.595), Color("e37a6c"), 0.12)
		_puff(Vector3(side * 0.05, 0.20, 0.67), Vector3(0.064, 0.146, 0.056), Props._paint(Color("f6deb4")))
		for z: float in [-0.24, 0.29]:
			legs.append(_puff(Vector3(side * 0.235, 0.12, z), Vector3(0.21, 0.14, 0.29), ears))
	for link in range(4):
		var tail := _puff(Vector3(0.08 + link * 0.086, 0.19 + link * 0.012, -0.48 - link * 0.14),
			Vector3(0.10 - link * 0.013, 0.09 - link * 0.013, 0.24), ears)
		tail.rotation.y = -0.46
		legs.append(tail)


func _roach() -> void:
	var shell := Props._pattern("roach_shell")
	var feet := Props._paint(Color("442f32"))
	for segment in range(4):
		_puff(Vector3(0, 0.23 + segment * 0.02, 0.36 - segment * 0.20), Vector3(0.61 - segment * 0.035, 0.30, 0.43), shell)
	_puff(Vector3(0, 0.245, 0.54), Vector3(0.45, 0.31, 0.32), shell)
	for side in [-1, 1]:
		_eye(Vector3(side * 0.165, 0.32, 0.662), Color("f0b953"), 0.11)
		var antenna := _puff(Vector3(side * 0.27, 0.51, 0.61), Vector3(0.06, 0.49, 0.06), feet)
		antenna.rotation.z = -side * 0.63
		antenna.rotation.x = 0.40
		for index in range(3):
			var leg := _puff(Vector3(side * 0.36, 0.16, 0.32 - index * 0.26), Vector3(0.35, 0.075, 0.085), feet)
			leg.rotation.z = -side * 0.42
			legs.append(leg)


func _chicken() -> void:
	var feathers := Props._pattern("chicken_feathers")
	var red := Props._paint(Color("c54e57"))
	var beak := Props._paint(Color("e2a53e"))
	_puff(Vector3(0, 0.42, -0.06), Vector3(0.61, 0.56, 0.73), feathers)
	_puff(Vector3(0, 0.74, 0.24), Vector3(0.40, 0.44, 0.39), feathers)
	_puff(Vector3(0, 0.68, 0.445), Vector3(0.24, 0.14, 0.29), beak)
	_puff(Vector3(0, 0.58, 0.395), Vector3(0.13, 0.18, 0.10), red)
	for i in range(3):
		_puff(Vector3(0, 0.97 + i * 0.018, 0.13 + i * 0.08), Vector3(0.12, 0.16 + i * 0.025, 0.13), red)
	for side in [-1, 1]:
		_eye(Vector3(side * 0.13, 0.80, 0.398), Color("f7b966"), 0.137)
		var wing := _puff(Vector3(side * 0.30, 0.48, -0.035), Vector3(0.23, 0.30, 0.52), feathers)
		wing.rotation.y = -side * 0.24
		legs.append(wing)
		legs.append(_puff(Vector3(side * 0.145, 0.13, 0.11), Vector3(0.16, 0.17, 0.28), beak))
		_puff(Vector3(side * 0.13, 0.57, -0.42), Vector3(0.17, 0.44, 0.18), feathers).rotation.x = -0.53


func _eye(point: Vector3, tint: Color, size: float) -> void:
	_puff(point, Vector3(size, size, size * 0.60), Props._paint(tint))
	_puff(point + Vector3(0, 0, size * 0.34), Vector3(size * 0.50, size * 0.61, size * 0.30), Props._paint(Color("221925")))


func _puff(point: Vector3, size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	return Props._sphere(model, point, size, material)
