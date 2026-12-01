extends CharacterBody3D

const SPEED := 4.5
const GRAVITY := 20.0

var target: Vector3
var look_yaw := 0.0
var look_pitch := 0.0
var view: Camera3D
var flashlight: SpotLight3D
var hand_prop: Node3D
var swing_tween: Tween


func setup(spawn: Vector3, tint: Color) -> void:
	position = spawn
	target = spawn
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.65
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 0.83
	add_child(collision)
	collision_layer = 0
	collision_mask = 1

	var apron := CapsuleMesh.new()
	apron.radius = 0.32
	apron.height = 1.15
	add_child(_mesh(apron, Vector3(0, 0.62, 0), tint))
	var head := SphereMesh.new()
	head.radius = 0.30
	head.height = 0.60
	add_child(_mesh(head, Vector3(0, 1.42, 0), Color("ecaf80")))
	var hat := BoxMesh.new()
	hat.size = Vector3(0.63, 0.18, 0.57)
	add_child(_mesh(hat, Vector3(0, 1.68, 0), Color("fff0d2")))


func enable_view() -> void:
	for child in get_children():
		if child is MeshInstance3D:
			child.hide()
	view = Camera3D.new()
	view.position.y = 1.53
	view.fov = 82.0
	add_child(view)
	view.make_current()
	flashlight = SpotLight3D.new()
	flashlight.light_color = Color("ffe2b9")
	flashlight.light_energy = 1.8
	flashlight.spot_range = 14.0
	flashlight.spot_angle = 28.0
	flashlight.hide()
	view.add_child(flashlight)


func toggle_flashlight() -> void:
	flashlight.visible = not flashlight.visible


func look(relative: Vector2) -> void:
	look_yaw -= relative.x * 0.0025
	look_pitch = clampf(look_pitch - relative.y * 0.0025, -1.4, 1.4)
	view.rotation = Vector3(look_pitch, look_yaw, 0.0)


func show_held(model: Node3D) -> void:
	if swing_tween:
		swing_tween.kill()
	if hand_prop:
		hand_prop.queue_free()
	hand_prop = model
	if view:
		view.add_child(model)
		model.position = Vector3(0.32, -0.27, -0.70)
		model.rotation_degrees.x = -16.0
	else:
		add_child(model)
		model.position = Vector3(0.37, 0.9, -0.22)


func animate_swing() -> void:
	if not hand_prop:
		return
	if swing_tween:
		swing_tween.kill()
	hand_prop.rotation_degrees.z = 0.0
	swing_tween = create_tween()
	swing_tween.tween_property(hand_prop, "rotation_degrees:z", -63.0, 0.09)
	swing_tween.tween_property(hand_prop, "rotation_degrees:z", 0.0, 0.18)


func move_on_host(intent: Vector2, delta: float) -> void:
	velocity.x = intent.x * SPEED
	velocity.z = intent.y * SPEED
	velocity.y -= GRAVITY * delta
	move_and_slide()


func _mesh(mesh: Mesh, offset: Vector3, color: Color) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	visual.mesh = mesh
	visual.position = offset
	visual.material_override = material
	return visual
