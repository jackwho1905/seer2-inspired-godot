class_name BattleSkill

var name: String
var category: String # physical / special / status
var power: int
var rage_cost: int
var description: String

func _init(
	p_name: String,
	p_category: String,
	p_power: int,
	p_rage_cost: int,
	p_description: String = ""
) -> void:
	name = p_name
	category = p_category
	power = p_power
	rage_cost = p_rage_cost
	description = p_description
