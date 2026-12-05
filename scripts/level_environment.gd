extends Node2D

const WORLD_WIDTH := 2280.0
const GROUND_Y := 230.0

func _draw() -> void:
	_draw_ruined_outskirts()
	_draw_rootwood_grove()
	_draw_glimmer_marsh()
	_draw_moonstone_approach()

func _draw_ruined_outskirts() -> void:
	draw_rect(Rect2(0.0, 82.0, 560.0, 148.0), Color("#303746", 0.34))
	for index in range(5):
		var x := 36.0 + float(index) * 116.0
		var height := 42.0 + float(index % 3) * 16.0
		draw_rect(Rect2(x, GROUND_Y - height, 13.0, height), Color("#55515a"))
		draw_rect(Rect2(x - 5.0, GROUND_Y - height - 5.0, 23.0, 6.0), Color("#8b7a70"))
		draw_line(Vector2(x + 3.0, GROUND_Y - height + 12.0), Vector2(x + 9.0, GROUND_Y - 9.0), Color("#292f3b"), 2.0)
	for x in [90.0, 280.0, 468.0]:
		draw_arc(Vector2(x, 186.0), 24.0, PI, TAU, 18, Color("#a28d7e", 0.72), 4.0, true)

func _draw_rootwood_grove() -> void:
	draw_rect(Rect2(560.0, 76.0, 560.0, 154.0), Color("#243b34", 0.36))
	for index in range(7):
		var x := 580.0 + float(index) * 84.0
		var trunk_width := 8.0 + float(index % 3) * 3.0
		var crown_y := 84.0 + float(index % 2) * 18.0
		draw_rect(Rect2(x, crown_y, trunk_width, GROUND_Y - crown_y), Color("#493f35", 0.9))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 24.0, crown_y + 15.0), Vector2(x - 12.0, crown_y - 20.0),
			Vector2(x + 7.0, crown_y - 32.0), Vector2(x + 28.0, crown_y - 12.0),
			Vector2(x + 22.0, crown_y + 16.0)
		]), Color("#48684d", 0.88))
		draw_line(Vector2(x + trunk_width * 0.5, GROUND_Y - 8.0), Vector2(x - 18.0, GROUND_Y - 1.0), Color("#88704a"), 2.0)

func _draw_glimmer_marsh() -> void:
	draw_rect(Rect2(1120.0, 72.0, 560.0, 158.0), Color("#183b43", 0.38))
	for index in range(6):
		var x := 1144.0 + float(index) * 92.0
		var crystal_height := 18.0 + float(index % 3) * 11.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 7.0, GROUND_Y - 5.0), Vector2(x - 3.0, GROUND_Y - crystal_height),
			Vector2(x + 2.0, GROUND_Y - crystal_height - 8.0), Vector2(x + 8.0, GROUND_Y - 5.0)
		]), Color("#5f9d91", 0.72))
		draw_line(Vector2(x + 1.0, GROUND_Y - crystal_height), Vector2(x + 1.0, GROUND_Y - 7.0), Color("#b7e4cf", 0.72), 1.0)
	for index in range(4):
		var pool_x := 1190.0 + float(index) * 142.0
		draw_arc(Vector2(pool_x, 224.0), 22.0 + float(index % 2) * 8.0, PI, TAU, 16, Color("#5aa7a0", 0.5), 2.0, true)
		draw_line(Vector2(pool_x - 14.0, 222.0), Vector2(pool_x + 15.0, 222.0), Color("#9bd6c2", 0.42), 1.0)

func _draw_moonstone_approach() -> void:
	draw_rect(Rect2(1680.0, 66.0, 600.0, 164.0), Color("#30384c", 0.38))
	for index in range(5):
		var x := 1710.0 + float(index) * 112.0
		var height := 48.0 + float(index % 3) * 17.0
		draw_rect(Rect2(x, GROUND_Y - height, 15.0, height), Color("#596579", 0.86))
		draw_rect(Rect2(x - 4.0, GROUND_Y - height - 5.0, 23.0, 6.0), Color("#aebdca"))
		draw_rect(Rect2(x + 4.0, GROUND_Y - height + 13.0, 4.0, 8.0), Color("#d9e7e8", 0.58))
	for index in range(3):
		var x := 1760.0 + float(index) * 206.0
		draw_arc(Vector2(x, 186.0), 31.0, PI, TAU, 20, Color("#aab9c9", 0.76), 4.0, true)
		draw_line(Vector2(x - 31.0, 186.0), Vector2(x - 31.0, 224.0), Color("#7c8ba0"), 4.0)
		draw_line(Vector2(x + 31.0, 186.0), Vector2(x + 31.0, 224.0), Color("#7c8ba0"), 4.0)
