class_name BattleCreature

var instance_id: String = ""
var species_id: String = ""
var form_id: String = ""

var name: String = "未知精灵"
var nickname: String = ""
var element: String = "无"
var level: int = 1

var max_hp: int = 100
var hp: int = 100
var rage: int = 20

var atk: int = 50
var sp_atk: int = 50
var def: int = 50
var sp_def: int = 50
var speed: int = 50

var base_hp: int = 100
var base_atk: int = 50
var base_sp_atk: int = 50
var base_def: int = 50
var base_sp_def: int = 50
var base_speed: int = 50

var personality: String = ""
var aptitude: Dictionary = {}
var star_soul: Dictionary = {}

var skills: Array = []
var portrait_path: String = ""

var trait_ids: Array = []
var tags: Array = []
var custom_data: Dictionary = {}

var stat_stages: Dictionary = {
	"atk": 0,
	"def": 0,
	"sp_atk": 0,
	"sp_def": 0,
	"speed": 0
}

var abnormal_statuses: Array = []
var special_effects: Array = []


func _init(data: Dictionary = {}) -> void:
	instance_id = str(data.get("instance_id", ""))
	species_id = str(data.get("species_id", ""))
	form_id = str(data.get("form_id", ""))

	name = str(data.get("name", "未知精灵"))
	nickname = str(data.get("nickname", ""))
	element = str(data.get("element", "无"))
	level = int(data.get("level", 1))

	base_hp = int(data.get("base_hp", data.get("max_hp", 100)))
	base_atk = int(data.get("base_atk", data.get("atk", 50)))
	base_sp_atk = int(data.get("base_sp_atk", data.get("sp_atk", 50)))
	base_def = int(data.get("base_def", data.get("def", 50)))
	base_sp_def = int(data.get("base_sp_def", data.get("sp_def", 50)))
	base_speed = int(data.get("base_speed", data.get("speed", 50)))

	max_hp = int(data.get("max_hp", base_hp))
	hp = int(data.get("hp", max_hp))
	rage = int(data.get("rage", 20))

	atk = int(data.get("atk", base_atk))
	sp_atk = int(data.get("sp_atk", base_sp_atk))
	def = int(data.get("def", base_def))
	sp_def = int(data.get("sp_def", base_sp_def))
	speed = int(data.get("speed", base_speed))

	personality = str(data.get("personality", ""))
	aptitude = data.get("aptitude", {})
	star_soul = data.get("star_soul", {})

	skills = data.get("skills", [])
	portrait_path = str(data.get("portrait_path", ""))

	trait_ids = data.get("trait_ids", [])
	tags = data.get("tags", [])
	custom_data = data.get("custom_data", {})


func is_dead() -> bool:
	return hp <= 0


func get_display_name() -> String:
	if nickname != "":
		return nickname
	return name


func has_trait(trait_id: String) -> bool:
	return trait_ids.has(trait_id)


func has_tag(tag: String) -> bool:
	return tags.has(tag)


func get_custom_value(key: String, default_value: Variant = null) -> Variant:
	return custom_data.get(key, default_value)
