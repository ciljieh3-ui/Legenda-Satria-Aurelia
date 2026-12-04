extends Node2D
## Forest dressing uses the project's licensed pixel-art layers as real scene nodes.

const MIDGROUND := preload("res://assets/source/karsiori/woods_background_layer_1.png")
const CANOPY := preload("res://assets/source/karsiori/woods_background_layer_3.png")
const FOREGROUND := preload("res://assets/source/karsiori/woods_foreground_layer_6.png")
const PROPS := preload("res://assets/goblin_forest_props.svg")
const FOREST_ENVIRONMENT := preload("res://assets/goblin_forest_environment.svg")
const FOREST_FOREGROUND := preload("res://assets/goblin_forest_foreground.svg")

var elapsed := 0.0
var foliage: Array[Sprite2D] = []
var fireflies: Array[Polygon2D] = []
var motes: Array[Polygon2D] = []
var mist_bands: Array[Polygon2D] = []
var stream_ripples: Array[Line2D] = []
var canopy_sprites: Array[Sprite2D] = []

func _ready() -> void:
	_build_forest_layers()
	_build_understory()
	_build_stream()
	_build_mist()
	_build_ambient_life()

func _process(delta: float) -> void:
	elapsed += delta
	for index in range(foliage.size()):
		var sprite := foliage[index]
		sprite.rotation = sin(elapsed * (0.8 + float(index % 3) * 0.13) + float(index)) * 0.025
	for index in range(canopy_sprites.size()):
		var canopy := canopy_sprites[index]
		canopy.rotation = sin(elapsed * 0.22 + float(index) * 1.8) * 0.006
	for index in range(fireflies.size()):
		var fly := fireflies[index]
		var origin: Vector2 = fly.get_meta("origin")
		var phase: float = fly.get_meta("phase")
		fly.position = origin + Vector2(sin(elapsed * 0.9 + phase) * 9.0, cos(elapsed * 1.3 + phase) * 5.0)
		var pulse := 0.35 + (sin(elapsed * 2.4 + phase) + 1.0) * 0.3
		fly.modulate.a = pulse
	for index in range(motes.size()):
		var mote := motes[index]
		var origin: Vector2 = mote.get_meta("origin")
		var phase: float = mote.get_meta("phase")
		mote.position = origin + Vector2(sin(elapsed * 0.42 + phase) * 13.0, sin(elapsed * 0.7 + phase) * 3.0)
	for index in range(mist_bands.size()):
		var mist := mist_bands[index]
		var origin: Vector2 = mist.get_meta("origin")
		var phase: float = mist.get_meta("phase")
		mist.position = origin + Vector2(sin(elapsed * 0.12 + phase) * 26.0, sin(elapsed * 0.2 + phase) * 2.0)
		mist.modulate.a = 0.12 + (sin(elapsed * 0.16 + phase) + 1.0) * 0.07
	for index in range(stream_ripples.size()):
		var ripple := stream_ripples[index]
		var origin: Vector2 = ripple.get_meta("origin")
		ripple.position = origin + Vector2(sin(elapsed * 1.8 + float(index)) * 5.0, sin(elapsed * 2.6 + float(index)) * 1.2)

func _build_forest_layers() -> void:
	_add_region_layer(FOREST_ENVIRONMENT, Rect2(1260, 0, 1020, 270), Vector2(1260, 0), -5, Color.WHITE)
	_add_region_layer(FOREST_FOREGROUND, Rect2(1260, 0, 1020, 270), Vector2(1260, 0), 3, Color.WHITE)
	for x in [1390.0, 1902.0]:
		_add_layer(MIDGROUND, Vector2(x, -8.0), -4, Color("#78938a"))
		_add_layer(CANOPY, Vector2(x, -8.0), -3, Color("#82968a"))
	for x in [1450.0, 1962.0]:
		var canopy := _add_layer(FOREGROUND, Vector2(x, -8.0), -1, Color("#a2a18a"))
		canopy_sprites.append(canopy)

func _add_region_layer(texture: Texture2D, region: Rect2, at: Vector2, depth: int, tint: Color) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.texture = texture
	layer.region_enabled = true
	layer.region_rect = region
	layer.centered = false
	layer.position = at
	layer.z_index = depth
	layer.modulate = tint
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(layer)
	return layer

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

func _build_understory() -> void:
	var shrub_regions := [
		Rect2(0, 0, 48, 64), Rect2(48, 0, 48, 64),
		Rect2(192, 0, 48, 64), Rect2(0, 64, 64, 64)
	]
	var shrub_positions := [
		Vector2(1510, 190), Vector2(1625, 198), Vector2(1770, 194),
		Vector2(1870, 201), Vector2(2050, 192), Vector2(2180, 198)
	]
	for index in range(shrub_positions.size()):
		var shrub := _atlas_sprite(shrub_regions[index % shrub_regions.size()], shrub_positions[index], 2)
		shrub.scale = Vector2(1.25, 1.25)
		foliage.append(shrub)
	var detail_regions := [
		Rect2(96, 0, 48, 64), Rect2(144, 0, 48, 64),
		Rect2(64, 64, 64, 64), Rect2(128, 64, 64, 64),
		Rect2(192, 64, 64, 64)
	]
	var detail_positions := [
		Vector2(1570, 205), Vector2(1695, 207), Vector2(1815, 207),
		Vector2(1995, 207), Vector2(2125, 206)
	]
	for index in range(detail_positions.size()):
		var detail := _atlas_sprite(detail_regions[index], detail_positions[index], 2)
		detail.scale = Vector2(1.1, 1.1)

func _atlas_sprite(region: Rect2, at: Vector2, depth: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = PROPS
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.centered = false
	sprite.position = at
	sprite.z_index = depth
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	return sprite


func _build_stream() -> void:
	var water := Polygon2D.new()
	water.polygon = PackedVector2Array([
		Vector2(1665, 222), Vector2(1710, 214), Vector2(1760, 220),
		Vector2(1810, 213), Vector2(1865, 222), Vector2(1920, 216),
		Vector2(1970, 224), Vector2(1970, 239), Vector2(1665, 239)
	])
	water.color = Color("#477f83", 0.88)
	water.z_index = -1
	add_child(water)
	for index in range(4):
		var ripple := Line2D.new()
		ripple.width = 1.4
		ripple.default_color = Color("#a8d6bd", 0.72)
		ripple.points = PackedVector2Array([Vector2(0, 0), Vector2(18, -1), Vector2(36, 0)])
		ripple.position = Vector2(1680 + index * 68, 222 + (index % 2) * 6)
		ripple.set_meta("origin", ripple.position)
		ripple.z_index = 0
		add_child(ripple)
		stream_ripples.append(ripple)
	for index in range(5):
		var stone := _atlas_sprite(Rect2(64, 64, 64, 64), Vector2(1685 + index * 57, 207 + (index % 2) * 5), 1)
		stone.scale = Vector2(0.55, 0.35)
		stone.modulate = Color("#a3a08a")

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
