extends Node2D
## Forest dressing uses the project's licensed pixel-art layers as real scene nodes.

const MIDGROUND := preload("res://assets/source/karsiori/woods_background_layer_1.png")
const CANOPY := preload("res://assets/source/karsiori/woods_background_layer_3.png")
const FOREGROUND := preload("res://assets/source/karsiori/woods_foreground_layer_6.png")

var elapsed := 0.0
var fireflies: Array[Polygon2D] = []
var motes: Array[Polygon2D] = []
var mist_bands: Array[Polygon2D] = []
var swaying_plants: Array[Node2D] = []
var forest_layers: Array[Sprite2D] = []
var wind_strength := 0.0

func _ready() -> void:
	_build_forest_layers()
	_build_understory()
	_build_mist()
	_build_ambient_life()

func _process(delta: float) -> void:
	elapsed += delta
	for index in range(forest_layers.size()):
		var layer := forest_layers[index]
		var origin: Vector2 = layer.get_meta("origin")
		var phase: float = layer.get_meta("phase")
		var wind_factor: float = layer.get_meta("wind_factor")
		layer.position = origin + Vector2(
			sin(elapsed * 0.48 + phase) * 0.65 + wind_strength * wind_factor,
			sin(elapsed * 0.31 + phase) * 0.28
		)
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
	for index in range(swaying_plants.size()):
		var plant := swaying_plants[index]
		var phase: float = plant.get_meta("phase")
		var amplitude: float = plant.get_meta("amplitude")
		var breeze := sin(elapsed * 0.72 + phase) + wind_strength / 42.0 * 0.35
		plant.rotation = breeze * amplitude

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
	layer.set_meta("origin", at)
	layer.set_meta("phase", float(depth + 5) * 0.73)
	layer.set_meta("wind_factor", 0.052 if depth >= 2 else 0.014)
	add_child(layer)
	forest_layers.append(layer)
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


func _build_understory() -> void:
	# Tree silhouettes remain the unmodified CC0 Karisori source layers above.
	# These lightweight fern and root accents are native Godot geometry, not imported artwork.
	for index in range(5):
		var plant := Node2D.new()
		var x := 1340.0 + float(index) * 170.0
		var y := 211.0 - float(index % 2) * 4.0
		plant.position = Vector2(x, y)
		plant.z_index = 1
		plant.set_meta("phase", float(index) * 1.4)
		plant.set_meta("amplitude", 0.035 + float(index % 3) * 0.008)
		for frond_index in range(5):
			var side := -1.0 if frond_index % 2 == 0 else 1.0
			var height := 10.0 + float(frond_index % 3) * 3.0
			var frond := Polygon2D.new()
			frond.polygon = PackedVector2Array([
				Vector2(0, 0), Vector2(side * 5.0, -height * 0.45),
				Vector2(side * (9.0 + float(frond_index)), -height),
				Vector2(side * 6.0, -height * 0.55), Vector2(1.0, 1.0)
			])
			frond.color = Color("#536f45") if frond_index % 2 == 0 else Color("#78905a")
			plant.add_child(frond)
		var root := Line2D.new()
		root.points = PackedVector2Array([Vector2(-10, 1), Vector2(-4, -2), Vector2(2, 1), Vector2(10, -3)])
		root.width = 2.0
		root.default_color = Color("#67513b")
		plant.add_child(root)
		add_child(plant)
		swaying_plants.append(plant)
