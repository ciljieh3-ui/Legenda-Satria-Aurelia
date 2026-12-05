extends Node

const SAVE_PATH := "user://lsa_save_v2.json"
var save_path := SAVE_PATH
var data: Dictionary = {
	"version": 2,
	"started": false,
	"cleared": {},
	"coins": 0,
	"letters": [],
	"skills": {"dash": false},
	"last_region": 1,
	"last_episode": 1,
	"ending": "",
	"progression": {"level": 1, "experience": 0},
	"fragments": [],
	"discoveries": [],
	"root_gate_open": false,
	"checkpoint_x": 90.0
}

func _ready() -> void:
	load_save()

func load_save() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int(parsed.get("version", 0)) != 2:
		return
	for key in data:
		if parsed.has(key):
			data[key] = parsed[key]
	if not data["fragments"] is Array:
		data["fragments"] = []
	else:
		var valid_fragments: Array[int] = []
		for fragment_id in data["fragments"]:
			var normalized_id := -1
			if typeof(fragment_id) == TYPE_INT:
				normalized_id = int(fragment_id)
			elif typeof(fragment_id) == TYPE_FLOAT and is_finite(float(fragment_id)) and is_equal_approx(float(fragment_id), roundf(float(fragment_id))):
				normalized_id = int(fragment_id)
			if normalized_id >= 0 and normalized_id not in valid_fragments:
				valid_fragments.append(normalized_id)
		valid_fragments.sort()
		data["fragments"] = valid_fragments
	if not data["discoveries"] is Array:
		data["discoveries"] = []
	else:
		var valid_discoveries: Array[String] = []
		for discovery_id in data["discoveries"]:
			if typeof(discovery_id) == TYPE_STRING and not discovery_id.is_empty() and discovery_id not in valid_discoveries:
				valid_discoveries.append(discovery_id)
		valid_discoveries.sort()
		data["discoveries"] = valid_discoveries
	if not data["cleared"] is Dictionary:
		data["cleared"] = {}
	if not data["letters"] is Array:
		data["letters"] = []
	if not data["progression"] is Dictionary:
		data["progression"] = {"level": 1, "experience": 0}
	data["root_gate_open"] = bool(data.get("root_gate_open", false))
	data["checkpoint_x"] = clampf(float(data.get("checkpoint_x", 90.0)), 90.0, 2200.0)
	data["coins"] = maxi(0, int(data.get("coins", 0)))

func write_save() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))

func clear_episode(region: int, episode: int) -> void:
	data["cleared"]["%d-%d" % [region, episode]] = true
	data["last_region"] = region
	data["last_episode"] = mini(episode + 1, 30)
	data["started"] = true
	write_save()

func save_coins(amount: int) -> void:
	data["coins"] = maxi(0, amount)
	write_save()

func has_fragment(fragment_id: int) -> bool:
	return fragment_id in data["fragments"]

func collect_fragment(fragment_id: int) -> void:
	if fragment_id < 0 or has_fragment(fragment_id):
		return
	data["fragments"].append(fragment_id)
	data["fragments"].sort()
	write_save()

func save_checkpoint(position_x: float) -> void:
	var next_checkpoint := clampf(position_x, 90.0, 2200.0)
	if next_checkpoint <= float(data["checkpoint_x"]):
		return
	data["checkpoint_x"] = next_checkpoint
	write_save()

func has_letter(letter_id: int) -> bool:
	return letter_id in data["letters"]

func collect_letter(letter_id: int) -> void:
	if not has_letter(letter_id):
		data["letters"].append(letter_id)
		data["letters"].sort()
		write_save()


func has_discovery(discovery_id: String) -> bool:
	return discovery_id in data["discoveries"]

func discover_landmark(discovery_id: String) -> bool:
	if discovery_id.is_empty() or has_discovery(discovery_id):
		return false
	data["discoveries"].append(discovery_id)
	data["discoveries"].sort()
	write_save()
	return true


func is_root_gate_open() -> bool:
	return bool(data.get("root_gate_open", false))

func unlock_root_gate() -> bool:
	if is_root_gate_open():
		return false
	data["root_gate_open"] = true
	write_save()
	return true
