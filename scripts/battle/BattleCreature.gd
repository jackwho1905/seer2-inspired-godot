class_name BattleCreature

var name: String
var element: String

var max_hp: int
var hp: int
var rage: int

var atk: int
var sp_atk: int
var def: int
var sp_def: int
var speed: int

var skills: Array

var portrait_path: String


func _init(
	p_name: String,
	p_element: String,
	p_max_hp: int,
	p_atk: int,
	p_sp_atk: int,
	p_def: int,
	p_sp_def: int,
	p_speed: int,
	p_skills: Array,
	p_portrait_path: String = ""
) -> void:
	name = p_name
	element = p_element
	max_hp = p_max_hp
	hp = max_hp
	rage = 20

	atk = p_atk
	sp_atk = p_sp_atk
	def = p_def
	sp_def = p_sp_def
	speed = p_speed

	skills = p_skills
	portrait_path = p_portrait_path


func is_dead() -> bool:
	return hp <= 0
