extends CharacterBody3D

const SPEED := 4.5
const GRAVITY := 20.0
const Avatar = preload("res://game/crew_avatar.gd")
const Profiles = preload("res://game/crew_profiles.gd")

var target: Vector3
var look_yaw := 0.0
var look_pitch := 0.0
var view: Camera3D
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
	var customer_look := Profiles.defaults()
	customer_look.shirt = tint
	avatar.apply(customer_look)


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
	if intent.length_squared() > 0.02:
		avatar.rotation.y = atan2(intent.x, intent.y)
