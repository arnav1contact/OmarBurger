extends CharacterBody3D

const SPEED := 4.5
const GRAVITY := 20.0
const JUMP_SPEED := 5.8
const Avatar = preload("res://game/crew_avatar.gd")
const Props = preload("res://game/props.gd")

var target: Vector3
var look_yaw := 0.0
var look_pitch := 0.0
var view: Camera3D
var front_view: Camera3D
var front_facing := false
var flashlight: SpotLight3D
var hand_prop: Node3D
var swing_tween: Tween
var avatar: Avatar
var name_tag: Label3D
var profile: Dictionary = {}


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

	avatar = Avatar.new()
	add_child(avatar)
	avatar.build()
	avatar.shirt.albedo_color = tint


func set_profile(look: Dictionary) -> void:
	if profile == look:
		return
	profile = look.duplicate()
	avatar.apply(profile)
	if name_tag == null:
		name_tag = Label3D.new()
		name_tag.position.y = 2.16
		name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_tag.pixel_size = 0.003
		name_tag.font_size = 48
		name_tag.outline_size = 10
		name_tag.modulate = Color("fff1cc")
		add_child(name_tag)
		name_tag.visible = view == null
	name_tag.text = profile.name


func enable_view() -> void:
	avatar.hide()
	if name_tag:
		name_tag.hide()
	view = Camera3D.new()
	view.position.y = 1.53
	view.fov = 82.0
	add_child(view)
	view.make_current()
	front_view = Camera3D.new()
	front_view.fov = 68.0
	add_child(front_view)
	flashlight = SpotLight3D.new()
	flashlight.light_color = Color("ffe2b9")
	flashlight.light_energy = 1.8
	flashlight.spot_range = 14.0
	flashlight.spot_angle = 28.0
	flashlight.hide()
	view.add_child(flashlight)


func toggle_flashlight() -> void:
	flashlight.visible = not flashlight.visible


func toggle_camera() -> void:
	front_facing = not front_facing
	avatar.visible = front_facing
	_attach_held()
	if front_facing:
		front_view.make_current()
	else:
		view.make_current()


func update_camera() -> void:
	if not front_facing:
		return
	var direction := Vector3.FORWARD.rotated(Vector3.UP, look_yaw)
	avatar.rotation.y = atan2(direction.x, direction.z)
	var focus := global_position + Vector3.UP * 0.99
	var shoulder := Vector3.RIGHT.rotated(Vector3.UP, look_yaw)
	var desired := focus + direction * 2.6 + shoulder * 0.24 + Vector3.UP * 0.31
	var ray := PhysicsRayQueryParameters3D.create(focus, desired, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	front_view.global_position = desired if hit.is_empty() else hit.position + hit.normal * 0.13
	if front_view.global_position.distance_squared_to(focus) > 0.01:
		front_view.look_at(focus)


func jump_on_host() -> void:
	if is_on_floor():
		velocity.y = JUMP_SPEED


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
	_attach_held()


func _attach_held() -> void:
	if hand_prop == null:
		return
	var first_person := view != null and not front_facing
	var holder: Node3D = view if first_person else avatar
	if hand_prop.get_parent() == null:
		holder.add_child(hand_prop)
	elif hand_prop.get_parent() != holder:
		hand_prop.reparent(holder, false)
	if first_person:
		hand_prop.position = Vector3(0.32, -0.27, -0.70)
		hand_prop.rotation_degrees = Vector3(-16, 0, 0)
	else:
		hand_prop.position = Vector3(0.37, 0.9, 0.22)
		hand_prop.rotation_degrees = Vector3.ZERO


func animate_swing() -> void:
	if not hand_prop:
		return
	if swing_tween:
		swing_tween.kill()
	hand_prop.rotation_degrees.z = 0.0
	swing_tween = create_tween()
	swing_tween.tween_property(hand_prop, "rotation_degrees:z", -63.0, 0.09)
	swing_tween.tween_property(hand_prop, "rotation_degrees:z", 0.0, 0.18)


func flash_flame() -> void:
	var burst := Node3D.new()
	view.add_child(burst)
	var flame := Props._paint(Color("fc8a3c"))
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for index in range(4):
		Props._sphere(burst, Vector3(0.23 - index * 0.049, -0.14 + index * 0.021, -0.90 - index * 0.20),
			Vector3(0.088 + index * 0.055, 0.072 + index * 0.036, 0.18), flame)
	var fade := burst.create_tween()
	fade.tween_property(burst, "scale", Vector3.ONE * 1.14, 0.09)
	fade.tween_callback(burst.queue_free)


func move_on_host(intent: Vector2, delta: float) -> void:
	velocity.x = intent.x * SPEED
	velocity.z = intent.y * SPEED
	velocity.y -= GRAVITY * delta
	move_and_slide()
	if intent.length_squared() > 0.02:
		avatar.rotation.y = atan2(intent.x, intent.y)
