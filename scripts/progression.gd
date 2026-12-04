extends RefCounted
class_name CharacterProgression

signal leveled_up(level: int)

const MAX_RANK := 10

var level: int = 1
var experience: int = 0
var skill_points: int = 0
var vitality_rank: int = 0
var agility_rank: int = 0

func experience_to_next() -> int:
	return 60 + ((level - 1) * 35)

func get_max_health() -> int:
	return 100 + ((level - 1) * 5) + (vitality_rank * 15)

func get_run_speed() -> float:
	return 118.0 + (agility_rank * 3.0)

func grant_experience(amount: int) -> int:
	if amount <= 0:
		return 0
	experience += amount
	var gained_levels := 0
	while experience >= experience_to_next():
		experience -= experience_to_next()
		level += 1
		skill_points += 1
		gained_levels += 1
		leveled_up.emit(level)
	return gained_levels

func spend_skill_point(attribute: String) -> bool:
	if skill_points <= 0:
		return false
	match attribute:
		"vitality":
			if vitality_rank >= MAX_RANK:
				return false
			vitality_rank += 1
		"agility":
			if agility_rank >= MAX_RANK:
				return false
			agility_rank += 1
		_:
			return false
	skill_points -= 1
	return true

func reset() -> void:
	level = 1
	experience = 0
	skill_points = 0
	vitality_rank = 0
	agility_rank = 0

func load_from(value: Variant) -> void:
	if not value is Dictionary:
		return
	level = maxi(1, int(value.get("level", 1)))
	experience = maxi(0, int(value.get("experience", 0)))
	skill_points = maxi(0, int(value.get("skill_points", 0)))
	vitality_rank = clampi(int(value.get("vitality_rank", 0)), 0, MAX_RANK)
	agility_rank = clampi(int(value.get("agility_rank", 0)), 0, MAX_RANK)

func to_dict() -> Dictionary:
	return {
		"level": level,
		"experience": experience,
		"skill_points": skill_points,
		"vitality_rank": vitality_rank,
		"agility_rank": agility_rank
	}
