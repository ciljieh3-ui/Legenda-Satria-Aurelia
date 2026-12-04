extends Node

const SAVE_PATH := "user://lsa_save_v2.json"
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
	"progression": {"level": 1, "experience": 0}
}

func _ready() -> void:
	load_save()

func load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and int(parsed.get("version", 0)) == 2:
		for key in data:
			if parsed.has(key):
				data[key] = parsed[key]

func write_save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))

func clear_episode(region: int, episode: int) -> void:
	data["cleared"]["%d-%d" % [region, episode]] = true
	data["last_region"] = region
	data["last_episode"] = mini(episode + 1, 30)
	data["started"] = true
	write_save()

func has_letter(letter_id: int) -> bool:
	return letter_id in data["letters"]

func collect_letter(letter_id: int) -> void:
	if not has_letter(letter_id):
		data["letters"].append(letter_id)
		data["letters"].sort()
		write_save()
