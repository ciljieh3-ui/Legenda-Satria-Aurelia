extends RefCounted
class_name CharacterProgression

signal leveled_up(level: int)

var level: int = 1
var experience: int = 0

func experience_to_next() -> int:
	return 60 + ((level - 1) * 35)

func grant_experience(amount: int) -> int:
	if amount <= 0:
		return 0
	experience += amount
	var gained_levels := 0
	while experience >= experience_to_next():
		experience -= experience_to_next()
		level += 1
		gained_levels += 1
		leveled_up.emit(level)
	return gained_levels

func reset() -> void:
	level = 1
	experience = 0

func load_from(value: Variant) -> void:
	if not value is Dictionary:
		return
	level = maxi(1, int(value.get("level", 1)))
	experience = maxi(0, int(value.get("experience", 0)))

func to_dict() -> Dictionary:
	return {
		"level": level,
		"experience": experience
	}
