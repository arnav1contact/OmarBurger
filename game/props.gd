extends RefCounted

const Ingredients = preload("res://game/ingredients.gd")
const Weapons = preload("res://game/weapons.gd")
const PATTERNS := {
	"raw": [Color("a5404c"), Color("e49b8a"), Color("f7c7ab"), 0.3],
	"cooked": [Color("4d271c"), Color("93513a"), Color("c47a4b"), 0.21],
	"mystery": [Color("414332"), Color("94a04d"), Color("aa6592"), 0.12],
	"scorched_mystery": [Color("303225"), Color("696c3b"), Color("b3a86d"), 0.22],
	"burnt": [Color("211820"), Color("43312e"), Color("63514a"), 0.36],
	"bun": [Color("b96b35"), Color("e6a84f"), Color("ffda91"), 0.17],
	"mold": [Color("efc46b"), Color("53785d"), Color("acc18a"), 0.095],
	"pickle": [Color("648437"), Color("a5bd51"), Color("d2d987"), 0.15],
	"lettuce": [Color("55772e"), Color("8eae46"), Color("c8d77a"), 0.2],
	"egg": [Color("dcc287"), Color("ae7e5b"), Color("efe1b2"), 0.22],
	"caviar": [Color("35213e"), Color("624b74"), Color("996da0"), 0.29],
	"glaze": [Color("242244"), Color("826cb1"), Color("f4c484"), 0.16],
	"rat_fur": [Color("66545c"), Color("8d7f77"), Color("beb09c"), 0.29],
	"roach_shell": [Color("462932"), Color("85502f"), Color("ac774d"), 0.17],
	"chicken_feathers": [Color("b9a69a"), Color("ead9b8"), Color("fff0cf"), 0.44],
	"cellar_cement": [Color("393439"), Color("57535a"), Color("676267"), 0.37],
}

static var textures: Dictionary = {}


static func food(raw: bool, mystery: bool, burger: bool, burnt := false, toppings := 0) -> Node3D:
	var model := Node3D.new()
	var meat := "raw" if raw else "cooked"
	if mystery:
		meat = "mystery" if raw else "scorched_mystery"
	if burnt:
		meat = "burnt"
	if not burger:
		_layer(model, Vector3.UP * 0.034, 0.205, 0.066, _pattern(meat))
		return model
	_layer(model, Vector3.UP * 0.035, 0.22, 0.07, _pattern("bun"))
	_layer(model, Vector3.UP * 0.085, 0.205, 0.06, _pattern(meat))
	var height := 0.124
	for kind in Ingredients.TOPPINGS:
		if toppings & Ingredients.flag(kind):
			_topping(model, kind, height)
			height += 0.024
	_bun_top(model, height + 0.018)
	return model


static func bun() -> Node3D:
	var model := Node3D.new()
	_layer(model, Vector3.UP * 0.041, 0.22, 0.078, _pattern("bun"))
	_bun_top(model, 0.084)
	return model


static func ingredient(kind: int) -> Node3D:
	if kind in [Ingredients.Kind.BEEF, Ingredients.Kind.MYSTERY_MEAT]:
		return food(true, kind == Ingredients.Kind.MYSTERY_MEAT, false)
	if kind == Ingredients.Kind.VODKA:
		return _bottle()
	var model := Node3D.new()
	if kind == Ingredients.Kind.BASEMENT_EGG:
		_sphere(model, Vector3(0, 0.17, 0), Vector3(0.23, 0.34, 0.24), _pattern("egg")).rotation.z = -0.24
		return model
	if kind == Ingredients.Kind.MIDNIGHT_GLAZE:
		_layer(model, Vector3.UP * 0.116, 0.111, 0.23, _pattern("glaze"))
		_layer(model, Vector3.UP * 0.24, 0.104, 0.038, _paint(Color("e0ab58")))
		return model
	if kind == Ingredients.Kind.BRINE_HEART:
		var brine := _paint(Color("b6ef54"))
		_sphere(model, Vector3(-0.085, 0.17, 0), Vector3(0.21, 0.24, 0.17), brine).rotation.z = 0.48
		_sphere(model, Vector3(0.085, 0.17, 0), Vector3(0.21, 0.24, 0.17), brine).rotation.z = -0.48
		return model
	_layer(model, Vector3.UP * 0.012, 0.23, 0.026, _paint(Color("7f8892")))
	if kind == Ingredients.Kind.MOLDY_CHEESE:
		var wedge := PrismMesh.new()
		wedge.size = Vector3(0.36, 0.145, 0.28)
		wedge.left_to_right = 0.08
		_piece(model, wedge, Vector3(0, 0.095, 0), _pattern("mold")).rotation.y = -0.31
	else:
		_topping(model, kind, 0.049)
		_topping(model, kind, 0.071)
	return model


static func _topping(model: Node3D, kind: int, y: float) -> void:
	match kind:
		Ingredients.Kind.BRINE_HEART:
			_layer(model, Vector3(0, y, 0), 0.207, 0.027, _paint(Color("b6ef54")))
		Ingredients.Kind.MOLDY_CHEESE:
			_box(model, Vector3(0.025, y, 0), Vector3(0.38, 0.022, 0.34), _pattern("mold")).rotation.y = 0.32
		Ingredients.Kind.VODKA:
			for index in range(5):
				var angle := float(index) * TAU / 5.0
				var point := Vector3(cos(angle) * 0.174, y, sin(angle) * 0.174)
				_sphere(model, point, Vector3(0.058, 0.021, 0.058), _paint(Color("8cc9de")))
		Ingredients.Kind.PICKLES:
			var rind := _paint(Color("3c5528"))
			for point in [Vector2(-0.105, -0.044), Vector2(0.094, -0.071), Vector2(0.035, 0.122)]:
				var at := Vector3(point.x, y, point.y)
				_layer(model, at, 0.088, 0.022, rind)
				_layer(model, at + Vector3.UP * 0.010, 0.075, 0.008, _pattern("pickle"))
		Ingredients.Kind.LETTUCE:
			for index in range(6):
				var angle := float(index) * TAU / 6.0
				_sphere(model, Vector3(cos(angle) * 0.131, y, sin(angle) * 0.131),
					Vector3(0.193, 0.025, 0.102), _pattern("lettuce")).rotation.y = -angle
		Ingredients.Kind.BASEMENT_EGG:
			_layer(model, Vector3(0, y, 0), 0.20, 0.021, _paint(Color("e9d7a3")))
			_layer(model, Vector3(0.047, y + 0.013, 0.04), 0.10, 0.022, _paint(Color("dca641")))
		Ingredients.Kind.ROACH_CAVIAR, Ingredients.Kind.MIDNIGHT_GLAZE:
			var profile := "caviar" if kind == Ingredients.Kind.ROACH_CAVIAR else "glaze"
			for index in range(7):
				var angle := index * TAU / 7.0
				_sphere(model, Vector3(cos(angle) * 0.166, y, sin(angle) * 0.166), Vector3(0.075, 0.042, 0.07), _pattern(profile))


static func _bottle() -> Node3D:
	var bottle := Node3D.new()
	var glass := _paint(Color(0.68, 0.84, 0.98, 0.27))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.17
	var liquid := _paint(Color(0.78, 0.89, 0.98, 0.28))
	liquid.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_box(bottle, Vector3(0, 0.188, 0), Vector3(0.226, 0.362, 0.16), glass)
	_box(bottle, Vector3(0, 0.123, 0), Vector3(0.198, 0.218, 0.132), liquid)
	var shoulder := CylinderMesh.new()
	shoulder.bottom_radius = 0.112
	shoulder.top_radius = 0.044
	shoulder.height = 0.083
	shoulder.radial_segments = 12
	_piece(bottle, shoulder, Vector3.UP * 0.385, glass).scale.z = 0.73
	var neck_glass := _paint(Color(0.68, 0.84, 0.98, 0.53))
	neck_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_layer(bottle, Vector3.UP * 0.451, 0.047, 0.081, neck_glass)
	_layer(bottle, Vector3.UP * 0.466, 0.05, 0.018, _paint(Color("749db3")))
	_layer(bottle, Vector3.UP * 0.496, 0.055, 0.055, _paint(Color("204d8f")))
	var label_stock := _paint(Color("e5edf4"))
	var shine := _paint(Color("b8d8e8"))
	for side in [-1, 1]:
		_box(bottle, Vector3(0, 0.185, side * 0.083), Vector3(0.202, 0.144, 0.008), label_stock)
		_box(bottle, Vector3(-0.093, 0.292, side * 0.081), Vector3(0.011, 0.07, 0.004), shine)
		var label := Label3D.new()
		label.text = "Arch's\nVodka"
		label.font_size = 80
		label.outline_size = 0
		label.line_spacing = -23.0
		label.pixel_size = 0.00066
		label.modulate = Color("194c9d")
		label.position = Vector3(0, 0.185, side * 0.089)
		label.rotation.y = PI if side == -1 else 0.0
		bottle.add_child(label)
	return bottle


static func _bun_top(root: Node3D, height: float) -> void:
	_sphere(root, Vector3(0, height, 0), Vector3(0.423, 0.128, 0.410), _pattern("bun"))
	var seed := _paint(Color("f6ddb0"))
	for index in range(7):
		var angle := index * TAU / 7.0
		_sphere(root, Vector3(cos(angle) * 0.102, height + 0.057, sin(angle) * 0.105),
			Vector3(0.020, 0.007, 0.010), seed).rotation.y = angle


static func spatula() -> Node3D:
	var model := Node3D.new()
	_box(model, Vector3(0, 0, 0.06), Vector3(0.055, 0.055, 0.24), _paint(Color("be4e38")))
	_box(model, Vector3(0, 0, -0.13), Vector3(0.16, 0.024, 0.15), _paint(Color("bdc2be")))
	return model


static func weapon(kind: int) -> Node3D:
	if kind == Weapons.Kind.SPATULA:
		return spatula()
	var model := Node3D.new()
	var steel := _paint(Color("b1b6bc"))
	var dark := _paint(Color("352c37"))
	var wood := _paint(Color("986046"))
	var orange := _paint(Color("aa5544"))
	match kind:
		Weapons.Kind.MACHETE:
			_box(model, Vector3(0, 0, 0.09), Vector3(0.065, 0.07, 0.24), dark)
			_box(model, Vector3(0, 0.02, -0.23), Vector3(0.025, 0.145, 0.43), steel)
			_box(model, Vector3(0.001, -0.058, -0.23), Vector3(0.027, 0.018, 0.40), _paint(Color("d1cfd0")))
		Weapons.Kind.SPIKED_BAT:
			_sphere(model, Vector3(0, 0.015, -0.18), Vector3(0.15, 0.17, 0.60), wood)
			_box(model, Vector3(0, 0, 0.12), Vector3(0.067, 0.075, 0.22), dark)
			for index in range(4):
				var tooth := _box(model, Vector3((0.064 if index % 2 == 0 else -0.064), 0.063, -0.18 - index * 0.065), Vector3(0.023, 0.12, 0.023), steel)
				tooth.rotation.z = 0.50 if index % 2 == 0 else -0.50
		Weapons.Kind.FLAMETHROWER:
			_box(model, Vector3(0, 0.04, 0.03), Vector3(0.14, 0.12, 0.41), orange)
			_box(model, Vector3(0, 0.07, -0.27), Vector3(0.072, 0.07, 0.29), steel)
			_sphere(model, Vector3(0.102, -0.12, -0.045), Vector3(0.15, 0.14, 0.40), _paint(Color("d6a34f")))
			_box(model, Vector3(0, -0.05, 0.15), Vector3(0.075, 0.16, 0.10), dark)
		Weapons.Kind.PLUNGER:
			_box(model, Vector3(0, 0, -0.095), Vector3(0.045, 0.05, 0.57), wood)
			var cup := CylinderMesh.new()
			cup.top_radius = 0.126
			cup.bottom_radius = 0.055
			cup.height = 0.12
			_piece(model, cup, Vector3(0, 0, -0.42), orange).rotation.x = -PI * 0.5
		Weapons.Kind.FRYING_PAN:
			_box(model, Vector3(0, 0, 0.04), Vector3(0.058, 0.035, 0.33), dark)
			_layer(model, Vector3(0, 0.015, -0.29), 0.195, 0.06, dark)
			_layer(model, Vector3(0, 0.045, -0.29), 0.168, 0.009, _paint(Color("51404b")))
	return model


static func _layer(root: Node3D, at: Vector3, radius: float, depth: float, material: StandardMaterial3D) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.radial_segments = 12
	_piece(root, mesh, at, material)


static func _box(root: Node3D, at: Vector3, size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _piece(root, mesh, at, material)


static func _sphere(root: Node3D, at: Vector3, size: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 6
	var piece := _piece(root, mesh, at, material)
	piece.scale = size
	return piece


static func _piece(root: Node3D, mesh: Mesh, at: Vector3, material: StandardMaterial3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	root.add_child(instance)
	return instance


static func _paint(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material


static func _pattern(id: String) -> StandardMaterial3D:
	if textures.has(id):
		return textures[id]
	var palette: Array = PATTERNS[id]
	var rng := RandomNumberGenerator.new()
	rng.seed = id.hash()
	var grain := FastNoiseLite.new()
	grain.seed = rng.randi_range(0, 99999)
	grain.frequency = palette[3]
	var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for y in range(32):
		for x in range(32):
			var patch := grain.get_noise_2d(x, y) + rng.randf_range(-0.09, 0.09)
			var base: Color = palette[0]
			var tint := base.lerp(palette[1], smoothstep(-0.16, 0.38, patch))
			if rng.randf() < (0.085 if id != "mold" else 0.21):
				tint = tint.lerp(palette[2], rng.randf_range(0.2, 0.65))
			image.set_pixel(x, y, tint)
	var material := _paint(Color.WHITE)
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.roughness = 0.86
	textures[id] = material
	return material
