extends CharacterBody3D

const SPEED := 4.5
const GRAVITY := 20.0
const JUMP_SPEED := 5.8
const EYE_HEIGHT := 1.53
const LEAN_DISTANCE := 0.62
const BODY_RADIUS := 0.30
const STAND_HEIGHT := 1.65
const CROUCH_HEIGHT := 0.95
const CROUCH_EYE_HEIGHT := 0.76
const SLIDE_SPEED := 8.5
const SLIDE_DURATION := 0.42
const SLIDE_RECOVERY := 0.65
const NAME_HEIGHT := 2.38
const HEALTH_HEIGHT := 2.16
const Avatar = preload("res://game/crew_avatar.gd")
const Props = preload("res://game/props.gd")

enum Posture { STANDING, CROUCHED, SLIDING }

var target: Vector3
var posture := Posture.STANDING
var body_shape := CapsuleShape3D.new()
var body_collision := CollisionShape3D.new()
var stand_clearance := CapsuleShape3D.new()
var slide_direction := Vector2.ZERO
var slide_time := 0.0
var recovery_time := 0.0
var look_yaw := 0.0
var look_pitch := 0.0
var view: Camera3D
var front_view: Camera3D
var front_facing := false
var lean := 0.0
var lean_clearance := SphereShape3D.new()
var flashlight: SpotLight3D
var hand_prop: Node3D
var swing_tween: Tween
var avatar: Avatar
var name_tag: Label3D
var health_bar: Label3D
var shown_health := Vector2i(-1, -1)
var bite_targeted := false
var profile: Dictionary = {}


func setup(spawn: Vector3, tint: Color) -> void:
	position = spawn
	target = spawn
	body_shape.radius = BODY_RADIUS
	body_shape.height = STAND_HEIGHT
	body_collision.shape = body_shape
	body_collision.position.y = STAND_HEIGHT * 0.5
	add_child(body_collision)
	stand_clearance.radius = BODY_RADIUS
	# Only test the upper part of the standing capsule so the floor cannot block recovery.
	stand_clearance.height = STAND_HEIGHT - CROUCH_HEIGHT + 2.0 * BODY_RADIUS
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
		name_tag.position.y = NAME_HEIGHT
		name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		name_tag.pixel_size = 0.004
		name_tag.font_size = 48
		name_tag.outline_size = 12
		add_child(name_tag)
		name_tag.visible = view == null
		health_bar = Label3D.new()
		health_bar.position.y = HEALTH_HEIGHT
		health_bar.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		health_bar.pixel_size = 0.0044
		health_bar.font_size = 38
		health_bar.outline_size = 4
		add_child(health_bar)
		health_bar.visible = view == null
	_update_name_tag()


func show_bite_target(targeted: bool) -> void:
	if name_tag == null or bite_targeted == targeted:
		return
	bite_targeted = targeted
	_update_name_tag()


func _update_name_tag() -> void:
	name_tag.text = "! " + profile.name if bite_targeted else profile.name
	name_tag.modulate = Color("ffb66e") if bite_targeted else Color("fff1cc")


func show_health(current: int, maximum: int) -> void:
	if health_bar == null or shown_health == Vector2i(current, maximum):
		return
	shown_health = Vector2i(current, maximum)
	health_bar.text = ("■ ".repeat(current) + "□ ".repeat(maximum - current)).strip_edges()
	health_bar.modulate = Color("8ff0b5") if current == maximum else Color("ffc676")
	if current <= 1:
		health_bar.modulate = Color("ff857a")


func enable_view() -> void:
	avatar.hide()
	if name_tag:
		name_tag.hide()
		health_bar.hide()
	lean_clearance.radius = 0.20
	view = Camera3D.new()
	view.position.y = EYE_HEIGHT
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


func update_camera(lean_input: float, delta: float) -> void:
	var eye_height := EYE_HEIGHT if posture == Posture.STANDING else CROUCH_EYE_HEIGHT
	if not front_facing:
		_update_lean(lean_input, delta, eye_height)
		return
	lean = 0.0
	view.position = Vector3.UP * eye_height
	view.rotation.z = 0.0
	var direction := Vector3.FORWARD.rotated(Vector3.UP, look_yaw)
	avatar.rotation.y = atan2(direction.x, direction.z)
	var focus := global_position + Vector3.UP * (eye_height - 0.54 * avatar.scale.y)
	var shoulder := Vector3.RIGHT.rotated(Vector3.UP, look_yaw)
	var desired := focus + direction * 2.6 + shoulder * 0.24 + Vector3.UP * 0.31
	var ray := PhysicsRayQueryParameters3D.create(focus, desired, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	front_view.global_position = desired if hit.is_empty() else hit.position + hit.normal * 0.13
	if front_view.global_position.distance_squared_to(focus) > 0.01:
		front_view.look_at(focus)


func _update_lean(lean_input: float, delta: float, eye_height: float) -> void:
	lean = move_toward(lean, lean_input, delta * 8.0) if posture == Posture.STANDING else 0.0
	var offset := Vector3.RIGHT.rotated(Vector3.UP, look_yaw) * lean * LEAN_DISTANCE
	var fraction := 1.0
	if not offset.is_zero_approx():
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = lean_clearance
		query.collision_mask = collision_mask
		query.transform.origin = global_position + Vector3.UP * eye_height
		var space := get_world_3d().direct_space_state
		# A shape cast ignores overlaps at its origin. Suppress lean during those frames.
		if not space.intersect_shape(query, 1).is_empty():
			fraction = 0.0
		else:
			query.motion = offset
			fraction = space.cast_motion(query)[0]
	view.position = Vector3.UP * eye_height + offset * fraction
	view.rotation.z = -lean * fraction * 0.13


func jump_on_host() -> void:
	if posture == Posture.STANDING and is_on_floor():
		velocity.y = JUMP_SPEED


func slide_on_host(direction: Vector2) -> void:
	if posture != Posture.STANDING or not is_on_floor() or velocity.y > 0.0 or recovery_time > 0.0:
		return
	if not direction.is_finite() or direction.length_squared() < 0.25 or direction.length_squared() > 1.01:
		return
	slide_direction = direction.normalized()
	slide_time = SLIDE_DURATION
	_set_body_posture(Posture.SLIDING)


func _set_body_posture(next: Posture) -> void:
	posture = next
	var height := STAND_HEIGHT if posture == Posture.STANDING else CROUCH_HEIGHT
	body_shape.height = height
	body_collision.position.y = height * 0.5


func _can_stand() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = stand_clearance
	query.collision_mask = collision_mask
	query.transform.origin = global_position + Vector3.UP * (STAND_HEIGHT - stand_clearance.height * 0.5)
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func reset_movement() -> void:
	velocity = Vector3.ZERO
	slide_time = 0.0
	recovery_time = 0.0
	_set_body_posture(Posture.STANDING)


func look(relative: Vector2) -> void:
	set_look(look_yaw - relative.x * 0.0025, look_pitch - relative.y * 0.0025)


func set_look(yaw: float, pitch: float) -> void:
	look_yaw = yaw
	look_pitch = clampf(pitch, -1.4, 1.4)
	view.rotation = Vector3(look_pitch, look_yaw, view.rotation.z)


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
	var holder: Node3D = view if first_person else avatar.arms[1]
	if hand_prop.get_parent() == null:
		holder.add_child(hand_prop)
	elif hand_prop.get_parent() != holder:
		hand_prop.reparent(holder, false)
	if first_person:
		hand_prop.position = Vector3(0.32, -0.27, -0.70)
		hand_prop.rotation_degrees = Vector3(-16, 0, 0)
	else:
		hand_prop.position = Vector3(0.37, 0.9, 0.22) - holder.position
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
	var before := position
	recovery_time = maxf(0.0, recovery_time - delta)
	var direction := intent
	var speed := SPEED if posture == Posture.STANDING else SPEED * 0.55
	if posture == Posture.SLIDING:
		direction = slide_direction
		speed = lerpf(SPEED * 0.55, SLIDE_SPEED, slide_time / SLIDE_DURATION)
	velocity.x = direction.x * speed
	velocity.z = direction.y * speed
	velocity.y -= GRAVITY * delta
	move_and_slide()
	if posture == Posture.SLIDING:
		slide_time = maxf(0.0, slide_time - delta)
		if slide_time == 0.0 or is_on_wall() or not is_on_floor():
			slide_time = 0.0
			recovery_time = SLIDE_RECOVERY
			_set_body_posture(Posture.CROUCHED)
	if posture == Posture.CROUCHED and _can_stand():
		_set_body_posture(Posture.STANDING)
	_walk_from(before, delta)
	if direction.length_squared() > 0.02:
		avatar.rotation.y = atan2(direction.x, direction.y)


func interpolate_on_client(delta: float) -> void:
	var before := position
	position = position.lerp(target, minf(delta * 18.0, 1.0))
	_walk_from(before, delta)


func _walk_from(before: Vector3, delta: float) -> void:
	var offset := position - before
	avatar.walk(Vector2(offset.x, offset.z).length(), SPEED, delta)
	avatar.scale.y = 1.0 if posture == Posture.STANDING else 0.59
	if posture == Posture.SLIDING:
		for leg in avatar.legs:
			leg.rotation.x = -1.0
		for arm in avatar.arms:
			arm.rotation.x = -0.55
		avatar.rotation.z = 0.0
	if name_tag:
		name_tag.position.y = NAME_HEIGHT * avatar.scale.y
		health_bar.position.y = HEALTH_HEIGHT * avatar.scale.y
