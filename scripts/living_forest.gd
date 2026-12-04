extends Node2D
## Forest dressing uses the project's licensed pixel-art layers as real scene nodes.

const MIDGROUND := preload("res://assets/source/karsiori/woods_background_layer_1.png")
const CANOPY := preload("res://assets/source/karsiori/woods_background_layer_3.png")
const FOREGROUND := preload("res://assets/source/karsiori/woods_foreground_layer_6.png")
const FOREST_PROPS := preload("res://assets/goblin_forest_props.svg")

var elapsed := 0.0
var fireflies: Array[Polygon2D] = []
var motes: Array[Polygon2D] = []
var mist_bands: Array[Polygon2D] = []
var swaying_trees: Array[Node2D] = []
var wind_strength := 0.0

func _ready() -> void:
	_build_forest_layers()
	_build_forest_props()
	_build_mist()
	_build_ambient_life()

func _process(delta: float) -> void:
	elapsed += delta
	for index in range(fireflies.size()):
		var fly := fireflies[index]
		var origin: Vector2 = fly.get_meta("origin")
		var phase: float = fly.get_meta("phase")
		fly.position = origin + Vector2(sin(elapsed * 0.9 + phase) * 9.0, cos(elapsed * 1.3 + phase) * 5.0)
		fly.modulate.a = 0.35 + (sin(elapsed * 2.4 + phase) + 1.0) * 0.3
	for index in range(motes.size()):
		var mote := motes[index]
		var origin: Vector2 = mote.get_meta("origin")
		var phase: float = mote.get_meta("phase")
		mote.position = origin + Vector2(sin(elapsed * 0.42 + phase) * 13.0 + wind_strength * 0.12, sin(elapsed * 0.7 + phase) * 3.0)
	for index in range(mist_bands.size()):
		var mist := mist_bands[index]
		var origin: Vector2 = mist.get_meta("origin")
		var phase: float = mist.get_meta("phase")
		mist.position = origin + Vector2(sin(elapsed * 0.12 + phase) * 26.0 + wind_strength * 0.2, sin(elapsed * 0.2 + phase) * 2.0)
		mist.modulate.a = 0.12 + (sin(elapsed * 0.16 + phase) + 1.0) * 0.07
	for index in range(swaying_trees.size()):
		var tree := swaying_trees[index]
		var phase: float = tree.get_meta("phase")
		var amplitude: float = tree.get_meta("amplitude")
		var breeze := sin(elapsed * 0.72 + phase) + sin(elapsed * 1.13 + phase * 0.6) * 0.28 + wind_strength / 42.0 * 0.42
		tree.rotation = breeze * amplitude
		tree.position.x = float(tree.get_meta("origin_x")) + sin(elapsed * 0.48 + phase) * 1.2

func _build_forest_layers() -> void:
	# Three licensed source layers create depth without generated or primitive tree silhouettes.
	for x in [1260.0, 1772.0]:
		_add_layer(MIDGROUND, Vector2(x, -8.0), -5, Color("#78916b"))
		_add_layer(CANOPY, Vector2(x, -8.0), -4, Color("#405b48"))
		_add_layer(FOREGROUND, Vector2(x, -8.0), 2, Color("#20372e", 0.88))

func _add_layer(texture: Texture2D, at: Vector2, depth: int, tint: Color) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.texture = texture
	layer.centered = false
	layer.position = at
	layer.z_index = depth
	layer.modulate = tint
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(layer)
	return layer

func _build_mist() -> void:
	for index in range(5):
		var mist := Polygon2D.new()
		var width := 100.0 + float(index % 2) * 34.0
		mist.polygon = PackedVector2Array([
			Vector2(0, 0), Vector2(width * 0.25, -4), Vector2(width * 0.6, -2),
			Vector2(width, 0), Vector2(width * 0.7, 5), Vector2(width * 0.2, 4)
		])
		mist.color = Color("#b9d0bd", 0.18)
		var origin := Vector2(1390 + index * 175, 145 + (index % 3) * 17)
		mist.position = origin
		mist.z_index = -2
		mist.set_meta("origin", origin)
		mist.set_meta("phase", float(index) * 1.37)
		add_child(mist)
		mist_bands.append(mist)

func _build_ambient_life() -> void:
	for index in range(9):
		var phase := float(index) * 1.71
		var origin := Vector2(1500.0 + float(index) * 82.0, 105.0 + float(index % 3) * 24.0)
		var fly := Polygon2D.new()
		fly.polygon = PackedVector2Array([Vector2(0, -2), Vector2(2, 0), Vector2(0, 2), Vector2(-2, 0)])
		fly.color = Color("#f2d78a")
		fly.position = origin
		fly.z_index = 1
		fly.set_meta("origin", origin)
		fly.set_meta("phase", phase)
		add_child(fly)
		fireflies.append(fly)
	for index in range(7):
		var phase := float(index) * 2.13
		var origin := Vector2(1530.0 + float(index) * 96.0, 175.0 + float(index % 2) * 12.0)
		var mote := Polygon2D.new()
		mote.polygon = PackedVector2Array([Vector2(0, -2), Vector2(2, 0), Vector2(0, 2), Vector2(-2, 0)])
		mote.color = Color("#9caf72", 0.72)
		mote.position = origin
		mote.z_index = 2
		mote.set_meta("origin", origin)
		mote.set_meta("phase", phase)
		add_child(mote)
		motes.append(mote)


func _build_forest_props() -> void:
	var props := [
		{"region": Rect2(0, 0, 40, 56), "position": Vector2(1300, 174), "depth": -1, "sway": true},
		{"region": Rect2(48, 0, 40, 56), "position": Vector2(1580, 174), "depth": -1, "sway": true},
		{"region": Rect2(96, 0, 32, 52), "position": Vector2(1400, 178), "depth": 1},
		{"region": Rect2(144, 0, 32, 52), "position": Vector2(1450, 178), "depth": 1},
		{"region": Rect2(192, 0, 40, 52), "position": Vector2(1640, 178), "depth": -1},
		{"region": Rect2(128, 64, 40, 64), "position": Vector2(1870, 166), "depth": -1},
		{"region": Rect2(192, 64, 40, 64), "position": Vector2(2090, 166), "depth": -1}
	]
	for prop in props:
		var atlas_texture := AtlasTexture.new()
		atlas_texture.atlas = FOREST_PROPS
		atlas_texture.region = prop["region"]
		var sprite := Sprite2D.new()
		sprite.texture = atlas_texture
		sprite.centered = true
		sprite.z_index = int(prop["depth"])
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if bool(prop.get("sway", false)):
			var pivot := Node2D.new()
			var prop_size: Vector2 = prop["region"].size
			pivot.position = prop["position"] + Vector2(prop_size.x * 0.5, prop_size.y)
			pivot.set_meta("phase", float(swaying_trees.size()) * 1.9)
			pivot.set_meta("amplitude", 0.025 if float(prop["position"].x) < 1500.0 else 0.045)
			pivot.set_meta("origin_x", pivot.position.x)
			sprite.position = Vector2(0.0, -prop_size.y * 0.5)
			pivot.add_child(sprite)
			add_child(pivot)
			swaying_trees.append(pivot)
		else:
			sprite.position = prop["position"] + prop["region"].size * 0.5
			add_child(sprite)
