extends Node3D

const Pest = preload("res://game/pest.gd")
const Ingredients = preload("res://game/ingredients.gd")
const Props = preload("res://game/props.gd")
const FIRST_EVENT := 35.0
const PEST_LIFE := 53.0
const DROP_LIFE := 40.0
const NO_DROP := -1
const LAB_POINT := Vector3(-1.4, 0, 1.55)

const SITES := [
	{"name": "Break Room", "point": Vector3(-4.65, 0, 8.25), "pests": [[Pest.Kind.RAT, 75], [Pest.Kind.ROACH, 25]]},
	{"name": "Cold Storage", "point": Vector3(0, 0, 7.95), "pests": [[Pest.Kind.RAT, 35], [Pest.Kind.ROACH, 65]]},
	{"name": "Stockroom", "point": Vector3(4.65, 0, 8.65), "pests": [[Pest.Kind.RAT, 40], [Pest.Kind.ROACH, 60]]},
	{"name": "Basement", "point": Vector3(4.65, -1.6, 16.90), "pests": [[Pest.Kind.RAT, 23], [Pest.Kind.ROACH, 17], [Pest.Kind.CHICKEN, 60]]},
]
const SITE_WEIGHTS := [[0, 19], [1, 16], [2, 25], [3, 40]]
const LOOSE_FINDS := [[Ingredients.Kind.LETTUCE, 43], [Ingredients.Kind.PICKLES, 34], [Ingredients.Kind.MOLDY_CHEESE, 20], [Ingredients.Kind.VODKA, 3]]
const DROP_TABLES := [
	[[Ingredients.Kind.PICKLES, 54], [Ingredients.Kind.MOLDY_CHEESE, 34], [Ingredients.Kind.VODKA, 11], [Ingredients.Kind.MIDNIGHT_GLAZE, 1]],
	[[Ingredients.Kind.MOLDY_CHEESE, 57], [Ingredients.Kind.PICKLES, 26], [Ingredients.Kind.VODKA, 10], [Ingredients.Kind.ROACH_CAVIAR, 6], [Ingredients.Kind.MIDNIGHT_GLAZE, 1]],
	[[Ingredients.Kind.LETTUCE, 36], [Ingredients.Kind.MOLDY_CHEESE, 21], [Ingredients.Kind.BASEMENT_EGG, 35], [Ingredients.Kind.VODKA, 6], [Ingredients.Kind.ROACH_CAVIAR, 1], [Ingredients.Kind.MIDNIGHT_GLAZE, 1]],
]

var rng := RandomNumberGenerator.new()
var pest: Pest
var site := -1
var drop_kind := NO_DROP
var drop_position: Vector3
var drop_model: Node3D
var event_wait := FIRST_EVENT
var lifetime := 0.0


func _ready() -> void:
	rng.randomize()


func reset() -> void:
	_clear_pest()
	_remove_drop()
	site = -1
	event_wait = FIRST_EVENT
	lifetime = 0.0


func tick(delta: float, players: Dictionary, automatic: bool) -> int:
	if pest != null or drop_kind != NO_DROP:
		if automatic:
			lifetime -= delta
			if lifetime <= 0.0:
				_clear_pest()
				_remove_drop()
				_pause_between_events()
				return 0
		return pest.hunt(delta, players) if pest != null else 0
	if not automatic:
		return 0
	event_wait -= delta
	if event_wait > 0.0:
		return 0
	site = _roll(SITE_WEIGHTS)
	var spot: Dictionary = SITES[site]
	if rng.randf() < 0.30:
		_make_drop(_roll(LOOSE_FINDS), spot.point)
	else:
		_spawn_pest(_roll(spot.pests), spot.point)
	return 0


func take(point: Vector3) -> int:
	if not can_take(point):
		return NO_DROP
	var ingredient := drop_kind
	_remove_drop()
	_pause_between_events()
	return ingredient


func can_take(point: Vector3) -> bool:
	return drop_kind != NO_DROP and point.distance_to(drop_position) < 1.28


func hit(damage: int) -> String:
	if pest == null:
		return ""
	pest.health -= damage
	var name: String = Pest.NAMES[pest.kind]
	if pest.health > 0:
		return "%s: %d hits left." % [name, pest.health]
	var kind := _roll(DROP_TABLES[pest.kind])
	var spot := pest.position
	_clear_pest()
	_make_drop(kind, spot)
	return "%s down. Pick up its %s with E." % [name, Ingredients.CATALOG[kind].name]


func hint(point: Vector3) -> String:
	var location: String = SITES[site].name if site >= 0 else "practice area"
	if can_take(point):
		return "E  Pick up %s" % Ingredients.CATALOG[drop_kind].name
	if drop_kind != NO_DROP:
		return "Find in %s: %s" % [location, Ingredients.CATALOG[drop_kind].name]
	if pest != null:
		return "%s spotted in %s" % [Pest.NAMES[pest.kind], location]
	return ""


func sample(kind: int) -> void:
	reset()
	if kind == Pest.NAMES.size():
		_make_drop(Ingredients.Kind.BASEMENT_EGG, LAB_POINT)
	else:
		_spawn_pest(kind, LAB_POINT)


func drop_loot(kind: int, at: Vector3) -> void:
	_remove_drop()
	_make_drop(kind, at)


func pack() -> PackedFloat32Array:
	var point := pest.position if pest != null else Vector3.ZERO
	return PackedFloat32Array([site, pest.kind if pest != null else -1, point.x, point.y, point.z,
		pest.rotation.y if pest != null else 0.0, pest.health if pest != null else 0, drop_kind,
		drop_position.x, drop_position.y, drop_position.z])


func receive(state: PackedFloat32Array) -> void:
	site = int(state[0])
	var kind := int(state[1])
	if kind < 0:
		_clear_pest()
	else:
		var point := Vector3(state[2], state[3], state[4])
		if pest == null or pest.kind != kind:
			_clear_pest()
			_spawn_pest(kind, point)
		pest.target = point
		pest.rotation.y = state[5]
		pest.health = int(state[6])
	var received_kind := int(state[7])
	var received_position := Vector3(state[8], state[9], state[10])
	if received_kind != drop_kind or (received_kind >= 0 and not received_position.is_equal_approx(drop_position)):
		_remove_drop()
		if received_kind >= 0:
			_make_drop(received_kind, received_position)


func update_visuals(delta: float, remote: bool) -> void:
	if pest != null:
		if remote:
			pest.position = pest.position.lerp(pest.target, minf(1.0, delta * 17.0))
		pest.animate(delta)
	if drop_model != null:
		drop_model.rotate_y(delta * 0.85)


func _spawn_pest(kind: int, at: Vector3) -> void:
	pest = Pest.new()
	pest.setup(kind, at)
	add_child(pest)
	lifetime = PEST_LIFE


func _clear_pest() -> void:
	if pest != null:
		pest.queue_free()
		pest = null


func _make_drop(kind: int, at: Vector3) -> void:
	drop_kind = kind
	drop_position = at
	drop_model = Props.ingredient(kind)
	drop_model.position = at + Vector3.UP * 0.11
	add_child(drop_model)
	var label := Label3D.new()
	label.text = Ingredients.CATALOG[kind].name
	label.font_size = 42
	label.pixel_size = 0.004
	label.modulate = Color("ffce86")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 0.75
	drop_model.add_child(label)
	lifetime = DROP_LIFE


func _remove_drop() -> void:
	if drop_model != null:
		drop_model.queue_free()
		drop_model = null
	drop_kind = NO_DROP
	drop_position = Vector3.ZERO


func _pause_between_events() -> void:
	site = -1
	event_wait = rng.randf_range(39.0, 55.0)


func _roll(table: Array) -> int:
	var total := 0
	for entry in table:
		total += int(entry[1])
	var roll := rng.randi_range(1, total)
	for entry in table:
		roll -= int(entry[1])
		if roll <= 0:
			return entry[0]
	return table.back()[0]
