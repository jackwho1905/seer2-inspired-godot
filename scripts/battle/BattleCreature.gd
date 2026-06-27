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

# 这里的 base_xxx 表示 100级目标能力值。
# 例如 base_atk = 500，表示100级时物攻大约500。
var base_hp: int = 500
var base_atk: int = 500
var base_sp_atk: int = 500
var base_def: int = 500
var base_sp_def: int = 500
var base_speed: int = 500

# 个体值：0~31，默认满个体。
var iv: Dictionary = {
	"hp": 31,
	"atk": 31,
	"def": 31,
	"sp_atk": 31,
	"sp_def": 31,
	"speed": 31
}

# 努力值：先保留接口，默认全0。
var ev: Dictionary = {
	"hp": 0,
	"atk": 0,
	"def": 0,
	"sp_atk": 0,
	"sp_def": 0,
	"speed": 0
}

# 性格修正：例如物攻1.1、速度0.9。
var nature_mod: Dictionary = {
	"atk": 1.0,
	"def": 1.0,
	"sp_atk": 1.0,
	"sp_def": 1.0,
	"speed": 1.0
}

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

	base_hp = int(data.get("base_hp", base_hp))
	base_atk = int(data.get("base_atk", base_atk))
	base_sp_atk = int(data.get("base_sp_atk", base_sp_atk))
	base_def = int(data.get("base_def", base_def))
	base_sp_def = int(data.get("base_sp_def", base_sp_def))
	base_speed = int(data.get("base_speed", base_speed))

	iv = data.get("iv", iv)
	ev = data.get("ev", ev)
	nature_mod = data.get("nature_mod", nature_mod)

	personality = str(data.get("personality", ""))
	aptitude = data.get("aptitude", {})
	star_soul = data.get("star_soul", {})

	skills = data.get("skills", [])
	portrait_path = str(data.get("portrait_path", ""))

	trait_ids = data.get("trait_ids", [])
	tags = data.get("tags", [])
	custom_data = data.get("custom_data", {})

	rage = int(data.get("rage", 20))

	if bool(data.get("auto_calc_stats", true)):
		recalc_stats(false)
	else:
		max_hp = int(data.get("max_hp", max_hp))
		hp = int(data.get("hp", max_hp))
		atk = int(data.get("atk", atk))
		sp_atk = int(data.get("sp_atk", sp_atk))
		def = int(data.get("def", def))
		sp_def = int(data.get("sp_def", sp_def))
		speed = int(data.get("speed", speed))


func calc_non_hp_stat(base_value: int, stat_key: String) -> int:
	var linear_value: float = float(base_value) * float(level) / 100.0

	var iv_factor: float = get_iv_factor(stat_key)
	var ev_factor: float = get_ev_factor(stat_key)
	var nature_value: float = float(nature_mod.get(stat_key, 1.0))

	var final_value: float = linear_value * iv_factor * ev_factor * nature_value

	return max(1, int(final_value))


func calc_hp_stat() -> int:
	var linear_value: float = float(base_hp) * float(level) / 100.0

	var iv_factor: float = get_iv_factor("hp")
	var ev_factor: float = get_ev_factor("hp")

	var final_value: float = linear_value * iv_factor * ev_factor

	# HP 略高于其他属性。
	final_value += 10.0 + float(level)

	return max(1, int(final_value))


func get_iv_factor(stat_key: String) -> float:
	var iv_value: int = int(iv.get(stat_key, 31))

	# IV 0~31 映射为 0.90~1.10。
	return 0.90 + float(iv_value) / 31.0 * 0.20


func get_ev_factor(stat_key: String) -> float:
	var ev_value: int = int(ev.get(stat_key, 0))

	# EV 0~252 最多提供约15%加成。
	var clamped_ev: int = clamp(ev_value, 0, 252)
	return 1.0 + float(clamped_ev) / 252.0 * 0.15


func recalc_stats(keep_hp_ratio: bool = false) -> void:
	var old_max_hp: int = max_hp
	var old_hp: int = hp

	max_hp = calc_hp_stat()

	atk = calc_non_hp_stat(base_atk, "atk")
	def = calc_non_hp_stat(base_def, "def")
	sp_atk = calc_non_hp_stat(base_sp_atk, "sp_atk")
	sp_def = calc_non_hp_stat(base_sp_def, "sp_def")
	speed = calc_non_hp_stat(base_speed, "speed")

	if keep_hp_ratio and old_max_hp > 0:
		var ratio: float = float(old_hp) / float(old_max_hp)
		hp = int(max_hp * ratio)
	else:
		hp = max_hp

	hp = clamp(hp, 0, max_hp)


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
