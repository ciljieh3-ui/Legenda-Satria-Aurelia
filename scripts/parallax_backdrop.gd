extends Node2D
## Layered dusk scenery with independent depth rates for a long side-scrolling route.

const WORLD_WIDTH := 2280.0

var follow_camera: Camera2D
var camera_x := 0.0
var elapsed := 0.0

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(follow_camera):
		camera_x = follow_camera.global_position.x
		position.x = camera_x * 0.66
	queue_redraw()

func _draw() -> void:
	_draw_horizon_haze()
	draw_set_transform(Vector2(-camera_x * 0.31, 0.0))
	_draw_far_ridge()
	_draw_mountain_chain()
	draw_set_transform(Vector2(-camera_x * 0.14, 0.0))
	_draw_distant_spires()
	draw_set_transform(Vector2.ZERO)
	_draw_cloud_bands()

func _draw_horizon_haze() -> void:
	draw_rect(Rect2(0.0, 118.0, WORLD_WIDTH, 42.0), Color("#b17a69", 0.075))
	draw_rect(Rect2(0.0, 153.0, WORLD_WIDTH, 26.0), Color("#8c6a67", 0.07))
	draw_rect(Rect2(0.0, 178.0, WORLD_WIDTH, 18.0), Color("#65717a", 0.055))
	for x in range(70, int(WORLD_WIDTH), 240):
		var pulse := 0.035 + (sin(elapsed * 0.42 + float(x) * 0.013) + 1.0) * 0.012
		draw_rect(Rect2(float(x), 137.0 + sin(float(x) * 0.021) * 4.0, 68.0, 2.0), Color(0.84, 0.62, 0.49, pulse))

func _draw_far_ridge() -> void:
	_draw_polygon([
		Vector2(0, 188), Vector2(115, 164), Vector2(245, 180),
		Vector2(390, 151), Vector2(530, 174), Vector2(700, 145),
		Vector2(845, 176), Vector2(1010, 150), Vector2(1170, 177),
		Vector2(1330, 146), Vector2(1505, 177), Vector2(1660, 150),
		Vector2(1830, 180), Vector2(2000, 151), Vector2(2160, 174),
		Vector2(WORLD_WIDTH, 158), Vector2(WORLD_WIDTH, 230), Vector2(0, 230)
	], Color("#172b40"))
	_draw_polygon([
		Vector2(0, 204), Vector2(190, 187), Vector2(340, 199),
		Vector2(520, 179), Vector2(690, 202), Vector2(860, 183),
		Vector2(1050, 200), Vector2(1220, 178), Vector2(1410, 202),
		Vector2(1590, 184), Vector2(1770, 204), Vector2(1950, 181),
		Vector2(2140, 200), Vector2(WORLD_WIDTH, 187),
		Vector2(WORLD_WIDTH, 230), Vector2(0, 230)
	], Color("#20394a"))

func _draw_mountain_chain() -> void:
	for offset in [0.0, 560.0, 1120.0, 1680.0]:
		_draw_polygon([
			Vector2(offset - 90, 184), Vector2(offset + 40, 112),
			Vector2(offset + 96, 145), Vector2(offset + 174, 88),
			Vector2(offset + 246, 151), Vector2(offset + 332, 118),
			Vector2(offset + 420, 184)
		], Color("#20364a"))
		_draw_polygon([
			Vector2(offset + 40, 112), Vector2(offset + 62, 125),
			Vector2(offset + 80, 119), Vector2(offset + 96, 145),
			Vector2(offset + 174, 88), Vector2(offset + 197, 112),
			Vector2(offset + 216, 107), Vector2(offset + 246, 151),
			Vector2(offset + 174, 130), Vector2(offset + 96, 163)
		], Color("#34485a"))

func _draw_distant_spires() -> void:
	for landmark in [
		[150.0, 150.0, 18.0], [470.0, 139.0, 23.0],
		[895.0, 143.0, 17.0], [1290.0, 135.0, 25.0],
		[1715.0, 146.0, 19.0], [2110.0, 132.0, 24.0]
	]:
		var x: float = landmark[0]
		var top: float = landmark[1]
		var width: float = landmark[2]
		draw_rect(Rect2(x, top, width, 230.0 - top), Color("#263b4b"))
		draw_rect(Rect2(x - 3.0, top - 5.0, width + 6.0, 5.0), Color("#425263"))
		_draw_polygon([
			Vector2(x - 4.0, top), Vector2(x + width * 0.5, top - 19.0),
			Vector2(x + width + 4.0, top)
		], Color("#3b3d49"))
		draw_rect(Rect2(x + width * 0.5 - 2.0, top + 12.0, 4.0, 8.0), Color("#8b7657"))

func _draw_cloud_bands() -> void:
	for cloud in [
		[90.0, 57.0, 54.0], [370.0, 42.0, 72.0],
		[760.0, 68.0, 48.0], [1110.0, 48.0, 64.0],
		[1510.0, 61.0, 58.0], [1900.0, 39.0, 76.0]
	]:
		var x: float = cloud[0] + fposmod(elapsed * 2.2 + float(cloud[0]) * 0.03, 46.0) - 23.0
		var y: float = cloud[1]
		var width: float = cloud[2]
		var shade := Color("#506072", 0.26)
		draw_rect(Rect2(x, y, width, 3.0), shade)
		draw_rect(Rect2(x + 9.0, y - 4.0, width - 20.0, 4.0), shade)
		draw_rect(Rect2(x + 18.0, y + 3.0, width - 28.0, 2.0), Color("#78818a", 0.13))

func _draw_polygon(points: Array, color: Color) -> void:
	var polygon := PackedVector2Array()
	for point in points:
		polygon.append(point)
	draw_colored_polygon(polygon, color)
