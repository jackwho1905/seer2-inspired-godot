class_name BattleSkill

var id: String = ""
var name: String = "未知技能"
var element: String = "无"

var category: String = "physical" # physical / special / status
var power: int = 0
var rage_cost: int = 0
var description: String = ""

var is_ultimate: bool = false
var learn_level: int = 1
var learn_condition: String = ""

var effect_ids: Array = []
var tags: Array = []
var custom_data: Dictionary = {}


func _init(data: Dictionary = {}) -> void:
	id = str(data.get("id", ""))
	name = str(data.get("name", "未知技能"))
	element = str(data.get("element", "无"))

	category = str(data.get("category", "physical"))
	power = int(data.get("power", 0))
	rage_cost = int(data.get("rage_cost", 0))
	description = str(data.get("description", ""))

	is_ultimate = bool(data.get("is_ultimate", false))
	learn_level = int(data.get("learn_level", 1))
	learn_condition = str(data.get("learn_condition", ""))

	effect_ids = data.get("effect_ids", [])
	tags = data.get("tags", [])
	custom_data = data.get("custom_data", {})


func is_damage_skill() -> bool:
	return category == "physical" or category == "special"


func has_tag(tag: String) -> bool:
	return tags.has(tag)


func has_effect(effect_id: String) -> bool:
	return effect_ids.has(effect_id)


func get_custom_value(key: String, default_value: Variant = null) -> Variant:
	return custom_data.get(key, default_value)
