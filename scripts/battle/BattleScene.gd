extends Control

var player: BattleCreature
var enemy: BattleCreature
var battle_finished: bool = false
var current_weather: String = "none"

@onready var player_hp_text: Label = %PlayerHPText
@onready var player_rage_text: Label = %PlayerRageText

@onready var enemy_hp_text: Label = %EnemyHPText
@onready var enemy_rage_text: Label = %EnemyRageText

@onready var player_hp_bar: ProgressBar = %PlayerHP
@onready var player_rage_bar: ProgressBar = %PlayerRage

@onready var enemy_hp_bar: ProgressBar = %EnemyHP
@onready var enemy_rage_bar: ProgressBar = %EnemyRage

@onready var player_name_label: Label = $Root/MainVBox/BattleField/PlayerSide/PlayerName
@onready var player_sprite: TextureRect = $Root/MainVBox/BattleField/PlayerSide/PlayerSprite

@onready var enemy_name_label: Label = $Root/MainVBox/BattleField/EnemySide/EnemyName
@onready var enemy_sprite: TextureRect = $Root/MainVBox/BattleField/EnemySide/EnemySprite

@onready var player_stat_row: HFlowContainer = %PlayerStatRow
@onready var player_abnormal_row: HFlowContainer = %PlayerAbnormalRow
@onready var player_special_row: HFlowContainer = %PlayerSpecialRow

@onready var enemy_stat_row: HFlowContainer = %EnemyStatRow
@onready var enemy_abnormal_row: HFlowContainer = %EnemyAbnormalRow
@onready var enemy_special_row: HFlowContainer = %EnemySpecialRow

@onready var battle_field: HBoxContainer = $Root/MainVBox/BattleField
@onready var middle_status: VBoxContainer = $Root/MainVBox/BattleField/MiddleStatus
@onready var player_side: VBoxContainer = $Root/MainVBox/BattleField/PlayerSide
@onready var enemy_side: VBoxContainer = $Root/MainVBox/BattleField/EnemySide

@onready var weather_label: Label = $Root/MainVBox/BattleField/MiddleStatus/WeatherLabel
@onready var round_label: Label = $Root/MainVBox/BattleField/MiddleStatus/RoundLabel
@onready var hint_label: Label = $Root/MainVBox/BattleField/MiddleStatus/HintLabel

@onready var battle_log: RichTextLabel = $Root/MainVBox/BottomPanel/BattleLog
@onready var skill_buttons: GridContainer = $Root/MainVBox/BottomPanel/SkillButtons

@onready var switch_button: Button = $Root/MainVBox/BottomPanel/ActionPanel/SwitchButton
@onready var item_button: Button = $Root/MainVBox/BottomPanel/ActionPanel/ItemButton
@onready var capture_button: Button = $Root/MainVBox/BottomPanel/ActionPanel/CaptureButton
@onready var escape_button: Button = $Root/MainVBox/BottomPanel/ActionPanel/EscapeButton
@onready var back_button: Button = $Root/MainVBox/BottomPanel/ActionPanel/BackToMapButton

@onready var tooltip_panel: PanelContainer = %TooltipPanel
@onready var tooltip_label: Label = %TooltipLabel

func _ready() -> void:
	back_button.pressed.connect(_on_back_to_map_pressed)
	switch_button.pressed.connect(_on_switch_pressed)
	item_button.pressed.connect(_on_item_pressed)
	capture_button.pressed.connect(_on_capture_pressed)
	escape_button.pressed.connect(_on_escape_pressed)
	
	setup_tooltip_panel()
	setup_layout()
	setup_test_battle()
	bind_skill_buttons()
	refresh_ui()

	add_log("战斗开始！")


func setup_test_battle() -> void:
	var skill_1 = BattleSkill.new({
		"id": "heavy_hit",
		"name": "重击",
		"element": "普通",
		"category": "physical",
		"power": 45,
		"rage_cost": 0,
		"description": "基础攻击。",
		"learn_level": 1
	})

	var skill_2 = BattleSkill.new({
		"id": "vine_strike",
		"name": "藤蔓打击",
		"element": "草木",
		"category": "physical",
		"power": 75,
		"rage_cost": 15,
		"description": "造成草木伤害。测试用：命中后附加烧伤。",
		"learn_level": 8,
		"effect_ids": ["apply_burn"]
	})

	var skill_3 = BattleSkill.new({
		"id": "growth",
		"name": "生长",
		"element": "草木",
		"category": "status",
		"power": 0,
		"rage_cost": 20,
		"description": "恢复少量体力。",
		"learn_level": 12,
		"effect_ids": ["heal_self"]
	})

	var skill_4 = BattleSkill.new({
		"id": "forest_rage",
		"name": "森之怒",
		"element": "草木",
		"category": "special",
		"power": 110,
		"rage_cost": 35,
		"description": "强力草木攻击。",
		"learn_level": 20
	})

	var skill_5 = BattleSkill.new({
		"id": "forest_ultimate",
		"name": "森罗万象",
		"element": "草木",
		"category": "special",
		"power": 150,
		"rage_cost": 100,
		"description": "消耗全部怒气的必杀技。",
		"is_ultimate": true,
		"learn_level": 36
	})
	
	player = BattleCreature.new({
		"instance_id": "test_player_001",
		"species_id": "leaf_beast",
		"form_id": "leaf_beast_basic",

		"name": "小叶兽",
		"element": "草木",
		"level": 10,

		"base_hp": 520,
		"base_atk": 480,
		"base_sp_atk": 430,
		"base_def": 450,
		"base_sp_def": 420,
		"base_speed": 460,

		"iv": {
			"hp": 31,
			"atk": 31,
			"def": 31,
			"sp_atk": 31,
			"sp_def": 31,
			"speed": 31
		},

		"ev": {
			"hp": 0,
			"atk": 0,
			"def": 0,
			"sp_atk": 0,
			"sp_def": 0,
			"speed": 0
		},

		"nature_mod": {
			"atk": 1.0,
			"def": 1.0,
			"sp_atk": 1.0,
			"sp_def": 1.0,
			"speed": 1.0
		},

		"personality": "平衡",

		"skills": [
			skill_1,
			skill_2,
			skill_3,
			skill_4,
			skill_5
		],

		"portrait_path": "res://assets/sprites/creatures/xiaoyeshou.png",

		"trait_ids": ["grass_beginner"],
		"tags": ["starter", "grass_family"],

		"custom_data": {}
	})

	var e_skill_1 = BattleSkill.new({
		"id": "shadow_hit",
		"name": "撞击",
		"element": "普通",
		"category": "physical",
		"power": 40,
		"rage_cost": 0,
		"description": "基础攻击。",
		"learn_level": 1
	})

	var e_skill_2 = BattleSkill.new({
		"id": "shadow_claw",
		"name": "暗影爪",
		"element": "暗影",
		"category": "physical",
		"power": 80,
		"rage_cost": 20,
		"description": "用暗影力量凝成利爪攻击对手。",
		"learn_level": 8
	})

	var e_skill_3 = BattleSkill.new({
		"id": "spore_confusion",
		"name": "迷惑孢子",
		"element": "暗影",
		"category": "status",
		"power": 0,
		"rage_cost": 20,
		"description": "释放诡异孢子干扰对手，有概率附加特殊状态。",
		"learn_level": 12,
		"effect_ids": ["apply_confusion_spore"]
	})

	var e_skill_4 = BattleSkill.new({
		"id": "dark_burst",
		"name": "暗影爆发",
		"element": "暗影",
		"category": "special",
		"power": 105,
		"rage_cost": 35,
		"description": "释放积蓄的暗影能量，对目标造成较高特殊伤害。",
		"learn_level": 20
	})

	var e_skill_5 = BattleSkill.new({
		"id": "nightmare_mushroom",
		"name": "噩梦菌域",
		"element": "暗影",
		"category": "special",
		"power": 150,
		"rage_cost": 100,
		"description": "影菇兽的必杀技，展开噩梦般的菌域攻击对手。",
		"is_ultimate": true,
		"learn_level": 36,
		"effect_ids": ["ultimate_shadow_damage"]
	})

	enemy = BattleCreature.new({
		"instance_id": "test_enemy_001",
		"species_id": "shadow_mushroom",
		"form_id": "shadow_mushroom_basic",

		"name": "影菇兽",
		"element": "暗影",
		"level": 10,

		"base_hp": 500,
		"base_atk": 470,
		"base_sp_atk": 440,
		"base_def": 420,
		"base_sp_def": 420,
		"base_speed": 430,

		"iv": {
			"hp": 31,
			"atk": 31,
			"def": 31,
			"sp_atk": 31,
			"sp_def": 31,
			"speed": 31
		},

		"ev": {
			"hp": 0,
			"atk": 0,
			"def": 0,
			"sp_atk": 0,
			"sp_def": 0,
			"speed": 0
		},

		"nature_mod": {
			"atk": 1.0,
			"def": 1.0,
			"sp_atk": 1.0,
			"sp_def": 1.0,
			"speed": 1.0
		},

		"personality": "阴沉",

		"skills": [
			e_skill_1,
			e_skill_2,
			e_skill_3,
			e_skill_4,
			e_skill_5
		],

		"portrait_path": "res://assets/sprites/creatures/yinggushou.png",

		"trait_ids": ["shadow_spore"],
		"tags": ["wild", "shadow_family", "mushroom_family"],

		"custom_data": {
			"capture_rate": 45,
			"ai_style": "normal"
		}
	})

	add_log("你派出了 %s！" % player.name)
	add_log("野生的 %s 出现了！" % enemy.name)
	
	add_log("%s Lv.%d：HP %d，物攻 %d，物防 %d，特攻 %d，特防 %d，速度 %d。" % [
		player.name,
		player.level,
		player.max_hp,
		player.atk,
		player.def,
		player.sp_atk,
		player.sp_def,
		player.speed
	])

	add_log("%s Lv.%d：HP %d，物攻 %d，物防 %d，特攻 %d，特防 %d，速度 %d。" % [
		enemy.name,
		enemy.level,
		enemy.max_hp,
		enemy.atk,
		enemy.def,
		enemy.sp_atk,
		enemy.sp_def,
		enemy.speed
	])
	
	player.stat_stages["atk"] = 1
	player.stat_stages["speed"] = -1

	player.abnormal_statuses.append({
		"id": "burn",
		"name": "烧伤",
		"description": "每回合损失少量体力，物理攻击造成的伤害降低。"
	})

	player.special_effects.append({
		"id": "vine_mark",
		"name": "藤蔓印记",
		"description": "受到草木系技能攻击时，额外受到伤害。",
		"duration": 3,
		"stacks": 2
	})

	enemy.stat_stages["def"] = -1

	enemy.abnormal_statuses.append({
		"id": "drowning",
		"name": "溺水",
		"description": "每回合损失少量体力，并可能降低速度。"
	})

	enemy.special_effects.append({
		"id": "shadow_corrosion",
		"name": "暗影侵蚀",
		"description": "受到暗影力量侵蚀，回合结束时损失怒气。",
		"duration": 2,
		"stacks": 1
	})


func bind_skill_buttons() -> void:
	for i in range(skill_buttons.get_child_count()):
		var button := skill_buttons.get_child(i) as Button

		if i < player.skills.size():
			var index := i
			button.pressed.connect(func(): on_player_skill(index))
		else:
			button.disabled = true


func on_player_skill(index: int) -> void:
	if battle_finished:
		return

	var skill: BattleSkill = player.skills[index]

	if player.rage < skill.rage_cost:
		add_log("怒气不足，无法使用 %s。" % skill.name)
		return

	use_skill(player, enemy, skill)

	if enemy.is_dead():
		battle_finished = true
		add_log("%s 被击败了！你胜利了！" % enemy.name)
		refresh_ui()
		return

	enemy_turn()

	if player.is_dead():
		battle_finished = true
		add_log("%s 被击败了……战斗失败。" % player.name)

	refresh_ui()

# 敌人ai
func enemy_turn() -> void:
	if battle_finished:
		return

	var skill: BattleSkill = choose_enemy_skill()
	use_skill(enemy, player, skill)
	
func choose_enemy_skill() -> BattleSkill:
	var ai_style: String = str(enemy.get_custom_value("ai_style", "normal"))

	match ai_style:
		"aggressive":
			return choose_enemy_skill_aggressive()

		"conservative":
			return choose_enemy_skill_conservative()

		_:
			return choose_enemy_skill_normal()
			
func choose_enemy_skill_normal() -> BattleSkill:
	var available_skills: Array[BattleSkill] = []

	for skill in enemy.skills:
		if enemy.rage >= skill.rage_cost:
			available_skills.append(skill)

	if available_skills.size() == 0:
		return enemy.skills[0]

	return available_skills[randi() % available_skills.size()]
	
func choose_enemy_skill_aggressive() -> BattleSkill:
	var best_skill: BattleSkill = enemy.skills[0]

	for skill in enemy.skills:
		if enemy.rage < skill.rage_cost:
			continue

		if skill.power > best_skill.power:
			best_skill = skill

	return best_skill
	
func choose_enemy_skill_conservative() -> BattleSkill:
	for skill in enemy.skills:
		if skill.category == "status" and enemy.rage >= skill.rage_cost:
			return skill

	return choose_enemy_skill_normal()

# 使用技能
func use_skill(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> void:
	attacker.rage -= skill.rage_cost
	attacker.rage = max(attacker.rage, 0)

	if skill.category == "status":
		var heal := 35
		attacker.hp = min(attacker.max_hp, attacker.hp + heal)
		attacker.rage = min(100, attacker.rage + 5)

		add_log("%s 使用了 %s，恢复了 %d 点体力。" % [
			attacker.name,
			skill.name,
			heal
		])
		return

	var damage := calc_damage(attacker, defender, skill)
	defender.hp = max(0, defender.hp - damage)
	
	apply_skill_effects(attacker, defender, skill)

	attacker.rage = min(100, attacker.rage + 8)
	defender.rage = min(100, defender.rage + 6)

	add_log("%s 使用了 %s，对 %s 造成 %d 点伤害。" % [
		attacker.name,
		skill.name,
		defender.name,
		damage
	])

func apply_skill_effects(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> void:
	for effect_id in skill.effect_ids:
		apply_one_skill_effect(str(effect_id), attacker, defender, skill)

	apply_trait_after_skill(attacker, defender, skill)
		
func apply_one_skill_effect(
	effect_id: String,
	attacker: BattleCreature,
	defender: BattleCreature,
	skill: BattleSkill
) -> void:
	match effect_id:
		"apply_burn":
			add_abnormal_status(defender, {
				"id": "burn",
				"name": "烧伤",
				"description": "每回合损失少量体力，物理攻击造成的伤害降低。"
			})
			add_log("%s 陷入了烧伤状态！" % defender.name)

		"apply_drowning":
			add_abnormal_status(defender, {
				"id": "drowning",
				"name": "溺水",
				"description": "每回合损失少量体力，并可能降低速度。"
			})
			add_log("%s 陷入了溺水状态！" % defender.name)

		"lower_speed":
			change_stat_stage(defender, "speed", -1)
			add_log("%s 的速度下降了！" % defender.name)

		"raise_atk":
			change_stat_stage(attacker, "atk", 1)
			add_log("%s 的物攻提升了！" % attacker.name)

		"vine_mark":
			add_special_effect(defender, {
				"id": "vine_mark",
				"name": "藤蔓印记",
				"description": "受到草木系技能攻击时，额外受到伤害。",
				"duration": 3,
				"stacks": 1
			})
			add_log("%s 被附加了藤蔓印记！" % defender.name)

		_:
			add_log("未实现的技能效果：%s" % effect_id)
			
func add_abnormal_status(creature: BattleCreature, status: Dictionary) -> void:
	var status_id: String = str(status.get("id", ""))

	for existing in creature.abnormal_statuses:
		if str(existing.get("id", "")) == status_id:
			return

	creature.abnormal_statuses.append(status)
	
func add_special_effect(creature: BattleCreature, effect: Dictionary) -> void:
	var effect_id: String = str(effect.get("id", ""))

	for existing in creature.special_effects:
		if str(existing.get("id", "")) == effect_id:
			var old_stacks: int = int(existing.get("stacks", 1))
			existing["stacks"] = old_stacks + int(effect.get("stacks", 1))

			if effect.has("duration"):
				existing["duration"] = effect["duration"]

			return

	creature.special_effects.append(effect)
	
func apply_trait_after_skill(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> void:
	if attacker.has_trait("shadow_spore") and skill.element == "暗影":
		if randf() < 0.25:
			add_special_effect(defender, {
				"id": "shadow_corrosion",
				"name": "暗影侵蚀",
				"description": "受到暗影力量侵蚀，回合结束时损失怒气。",
				"duration": 2,
				"stacks": 1
			})
			add_log("%s 的特性触发：%s 被暗影侵蚀！" % [
				attacker.name,
				defender.name
			])
	
func change_stat_stage(creature: BattleCreature, stat_key: String, delta: int) -> void:
	var old_value: int = int(creature.stat_stages.get(stat_key, 0))
	var new_value: int = clamp(old_value + delta, -6, 6)
	creature.stat_stages[stat_key] = new_value

func calc_damage(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> int:
	if skill.power <= 0:
		return 0

	var attack_value: int = get_effective_attack_value(attacker, skill)
	var defense_value: int = get_effective_defense_value(defender, skill)

	var level_factor: float = attacker.level * 0.4 + 2.0

	var base_damage: float = (
		level_factor
		* float(skill.power)
		* float(attack_value)
		/ float(max(1, defense_value))
		/ 50.0
		+ 2.0
	)

	var element_factor: float = get_element_factor(skill.element, defender.element)
	var same_element_bonus: float = get_same_element_bonus(attacker, skill)
	var weather_factor: float = get_weather_damage_factor(attacker, defender, skill)
	var special_factor: float = get_special_damage_factor(attacker, defender, skill)
	var random_factor: float = randf_range(0.85, 1.0)

	var final_damage: int = int(
		base_damage
		* element_factor
		* same_element_bonus
		* weather_factor
		* special_factor
		* random_factor
	)

	return max(1, final_damage)
	
func get_effective_attack_value(attacker: BattleCreature, skill: BattleSkill) -> int:
	var stat_key: String
	var base_value: int

	if skill.category == "special":
		stat_key = "sp_atk"
		base_value = attacker.sp_atk
	else:
		stat_key = "atk"
		base_value = attacker.atk

	var stage: int = int(attacker.stat_stages.get(stat_key, 0))
	var stage_factor: float = get_stage_factor(stage)

	return max(1, int(base_value * stage_factor))


func get_effective_defense_value(defender: BattleCreature, skill: BattleSkill) -> int:
	var stat_key: String
	var base_value: int

	if skill.category == "special":
		stat_key = "sp_def"
		base_value = defender.sp_def
	else:
		stat_key = "def"
		base_value = defender.def

	var stage: int = int(defender.stat_stages.get(stat_key, 0))
	var stage_factor: float = get_stage_factor(stage)

	return max(1, int(base_value * stage_factor))


func get_stage_factor(stage: int) -> float:
	stage = clamp(stage, -6, 6)

	if stage >= 0:
		return float(2 + stage) / 2.0
	else:
		return 2.0 / float(2 - stage)
		
func get_element_factor(skill_element: String, defender_element: String) -> float:
	if skill_element == "火" and defender_element == "草木":
		return 2.0
	if skill_element == "草木" and defender_element == "水":
		return 2.0
	if skill_element == "水" and defender_element == "火":
		return 2.0

	if skill_element == "草木" and defender_element == "火":
		return 0.5
	if skill_element == "火" and defender_element == "水":
		return 0.5
	if skill_element == "水" and defender_element == "草木":
		return 0.5

	return 1.0
	
func get_same_element_bonus(attacker: BattleCreature, skill: BattleSkill) -> float:
	if skill.element == attacker.element:
		return 1.2

	return 1.0
	
func get_weather_damage_factor(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> float:
	match current_weather:
		"sunny":
			if skill.element == "火":
				return 1.2
			if skill.element == "水":
				return 0.8

		"rain":
			if skill.element == "水":
				return 1.2
			if skill.element == "火":
				return 0.8

	return 1.0

func get_special_damage_factor(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> float:
	var factor: float = 1.0

	# 示例：小叶兽的草木新手特性，草木系技能增伤10%。
	if attacker.has_trait("grass_beginner") and skill.element == "草木":
		factor *= 1.1

	# 示例：藤蔓印记。目标身上有藤蔓印记时，受到草木技能额外伤害。
	for effect in defender.special_effects:
		var effect_id: String = str(effect.get("id", ""))

		match effect_id:
			"vine_mark":
				if skill.element == "草木":
					var stacks: int = int(effect.get("stacks", 1))
					factor *= 1.0 + 0.1 * stacks

	return factor
	

func refresh_ui() -> void:
	player_name_label.text = "%s Lv.%d（%s）" % [
		player.get_display_name(),
		player.level,
		player.element
	]

	enemy_name_label.text = "%s Lv.%d（%s）" % [
		enemy.get_display_name(),
		enemy.level,
		enemy.element
	]

	player_hp_bar.max_value = player.max_hp
	player_hp_bar.value = player.hp
	player_hp_text.text = "%d / %d" % [player.hp, player.max_hp]

	player_rage_bar.max_value = 100
	player_rage_bar.value = player.rage
	player_rage_text.text = "%d / 100" % player.rage

	enemy_hp_bar.max_value = enemy.max_hp
	enemy_hp_bar.value = enemy.hp
	enemy_hp_text.text = "%d / %d" % [enemy.hp, enemy.max_hp]

	enemy_rage_bar.max_value = 100
	enemy_rage_bar.value = enemy.rage
	enemy_rage_text.text = "%d / 100" % enemy.rage
	
	if player.portrait_path != "":
		player_sprite.texture = load(player.portrait_path)

	if enemy.portrait_path != "":
		enemy_sprite.texture = load(enemy.portrait_path)

	refresh_status_panels()
	refresh_skill_buttons()
	
func refresh_status_panels() -> void:
	refresh_creature_status_panel(
		player,
		player_stat_row,
		player_abnormal_row,
		player_special_row
	)

	refresh_creature_status_panel(
		enemy,
		enemy_stat_row,
		enemy_abnormal_row,
		enemy_special_row
	)
	
func refresh_creature_status_panel(
	creature: BattleCreature,
	stat_row: HFlowContainer,
	abnormal_row: HFlowContainer,
	special_row: HFlowContainer
) -> void:
	clear_container(stat_row)
	clear_container(abnormal_row)
	clear_container(special_row)

	add_row_title(stat_row, "数值：")
	add_stat_stage_chips(creature, stat_row)

	add_row_title(abnormal_row, "异常：")
	add_abnormal_status_chips(creature, abnormal_row)

	add_row_title(special_row, "特殊：")
	add_special_effect_chips(creature, special_row)
	
func clear_container(container: Container) -> void:
	for child in container.get_children():
		child.queue_free()
		
func add_row_title(container: Container, text: String) -> void:
	var label: Label = Label.new()
	label.text = text
	label.custom_minimum_size = Vector2(48, 24)
	container.add_child(label)
	
func add_stat_stage_chips(creature: BattleCreature, row: HFlowContainer) -> void:
	var has_change: bool = false

	var stat_names: Dictionary = {
		"atk": "物攻",
		"def": "物防",
		"sp_atk": "特攻",
		"sp_def": "特防",
		"speed": "速度"
	}

	for key in stat_names.keys():
		var stage: int = creature.stat_stages.get(key, 0)

		if stage == 0:
			continue

		has_change = true

		var display_name: String = stat_names[key]
		var text: String
		var desc: String

		if stage > 0:
			text = "%s↑%d" % [display_name, stage]
			desc = "%s提升%d级。" % [display_name, stage]
		else:
			text = "%s↓%d" % [display_name, abs(stage)]
			desc = "%s降低%d级。" % [display_name, abs(stage)]

		row.add_child(make_status_chip(text, desc))

	if not has_change:
		row.add_child(make_status_chip("无变化", "当前没有能力等级变化。"))
		
func add_abnormal_status_chips(creature: BattleCreature, row: HFlowContainer) -> void:
	if creature.abnormal_statuses.size() == 0:
		row.add_child(make_status_chip("正常", "当前没有异常状态。"))
		return

	for status in creature.abnormal_statuses:
		var name: String = status.get("name", "未知异常")
		var desc: String = status.get("description", "暂无说明。")

		row.add_child(make_status_chip(name, desc))
		
func add_special_effect_chips(creature: BattleCreature, row: HFlowContainer) -> void:
	if creature.special_effects.size() == 0:
		row.add_child(make_status_chip("无", "当前没有特殊效果。"))
		return

	for effect in creature.special_effects:
		var name: String = effect.get("name", "未知效果")
		var desc: String = effect.get("description", "暂无说明。")
		var duration: int = effect.get("duration", -1)
		var stacks: int = effect.get("stacks", 1)

		var text: String = name

		if stacks > 1:
			text += "x%d" % stacks

		if duration > 0:
			text += "(%d)" % duration

		row.add_child(make_status_chip(text, desc))

func make_status_chip(text: String, tooltip: String) -> Button:
	var chip: Button = Button.new()
	chip.text = text
	chip.focus_mode = Control.FOCUS_NONE
	chip.mouse_default_cursor_shape = Control.CURSOR_HELP
	chip.custom_minimum_size = Vector2(56, 24)

	set_custom_tooltip(chip, tooltip)

	return chip


func setup_layout() -> void:
	# 中间信息尺寸
	battle_field.custom_minimum_size = Vector2(900, 360)
	battle_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_field.size_flags_vertical = Control.SIZE_FILL
	battle_field.add_theme_constant_override("separation", 40)

	player_side.custom_minimum_size = Vector2(280, 340)
	middle_status.custom_minimum_size = Vector2(240, 340)
	enemy_side.custom_minimum_size = Vector2(280, 340)

	player_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle_status.size_flags_horizontal = Control.SIZE_FILL

	middle_status.add_theme_constant_override("separation", 12)
	
	# 立绘固定尺寸
	player_sprite.custom_minimum_size = Vector2(260, 240)
	enemy_sprite.custom_minimum_size = Vector2(260, 240)

	player_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	enemy_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE

	player_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	enemy_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	player_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 血条、怒气条、状态栏固定尺寸
	
	player_stat_row.custom_minimum_size = Vector2(240, 24)
	player_abnormal_row.custom_minimum_size = Vector2(240, 24)
	player_special_row.custom_minimum_size = Vector2(240, 48)

	enemy_stat_row.custom_minimum_size = Vector2(240, 24)
	enemy_abnormal_row.custom_minimum_size = Vector2(240, 24)
	enemy_special_row.custom_minimum_size = Vector2(240, 48)
	
	player_hp_bar.show_percentage = false
	enemy_hp_bar.show_percentage = false

	player_rage_bar.show_percentage = false
	enemy_rage_bar.show_percentage = false
	
	player_hp_text.custom_minimum_size = Vector2(80, 22)
	enemy_hp_text.custom_minimum_size = Vector2(80, 22)

	player_rage_text.custom_minimum_size = Vector2(80, 18)
	enemy_rage_text.custom_minimum_size = Vector2(80, 18)
	
	player_hp_bar.custom_minimum_size = Vector2(180, 22)
	enemy_hp_bar.custom_minimum_size = Vector2(180, 22)

	player_rage_bar.custom_minimum_size = Vector2(180, 18)
	enemy_rage_bar.custom_minimum_size = Vector2(180, 18)

	# 日志固定大小，只在内部滚动
	battle_log.custom_minimum_size = Vector2(360, 180)
	battle_log.scroll_active = true
	battle_log.scroll_following = true

	# 技能栏
	skill_buttons.columns = 2
	skill_buttons.custom_minimum_size = Vector2(360, 180)

	for child in skill_buttons.get_children():
		var button := child as Button
		if button != null:
			button.custom_minimum_size = Vector2(170, 52)

	# 操作按钮
	var action_buttons: Array[Button] = [
		switch_button,
		item_button,
		capture_button,
		escape_button,
		back_button
	]

	for button in action_buttons:
		if button != null:
			button.custom_minimum_size = Vector2(140, 32)

func refresh_skill_buttons() -> void:
	for i in range(skill_buttons.get_child_count()):
		var button := skill_buttons.get_child(i) as Button

		if button == null:
			continue

		if i >= player.skills.size():
			button.disabled = true
			button.text = "-"
			set_custom_tooltip(button, "")
			continue

		var skill: BattleSkill = player.skills[i]

		if i == 4:
			button.text = "必杀技：%s\n威力:%d 怒气:%d" % [
				skill.name,
				skill.power,
				skill.rage_cost
			]
		else:
			button.text = "%s\n威力:%d 怒气:%d" % [
				skill.name,
				skill.power,
				skill.rage_cost
			]

		if player.rage < skill.rage_cost:
			button.text += "\n怒气不足"

		set_custom_tooltip(button, build_skill_tooltip(skill))
		button.mouse_default_cursor_shape = Control.CURSOR_HELP

		# 暂时不因怒气不够而禁用技能
		button.disabled = battle_finished
		
		
# 自定义悬浮框
func setup_tooltip_panel() -> void:
	tooltip_panel.visible = false
	tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_panel.z_index = 100

	tooltip_label.custom_minimum_size = Vector2(260, 0)
	tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
func set_custom_tooltip(control: Control, text: String) -> void:
	control.tooltip_text = ""
	control.set_meta("custom_tooltip", text)

	if control.has_meta("custom_tooltip_connected"):
		return

	control.set_meta("custom_tooltip_connected", true)

	control.mouse_entered.connect(func(): show_custom_tooltip(control))
	control.mouse_exited.connect(hide_custom_tooltip)

func show_custom_tooltip(control: Control) -> void:
	if not control.has_meta("custom_tooltip"):
		return

	var text: String = str(control.get_meta("custom_tooltip"))

	if text == "":
		return

	tooltip_label.text = text
	tooltip_panel.visible = true
	update_tooltip_position()

func hide_custom_tooltip() -> void:
	tooltip_panel.visible = false

func _process(_delta: float) -> void:
	if tooltip_panel.visible:
		update_tooltip_position()

func update_tooltip_position() -> void:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var offset: Vector2 = Vector2(16, 16)
	var target_pos: Vector2 = mouse_pos + offset

	var viewport_size: Vector2 = get_viewport_rect().size
	var panel_size: Vector2 = tooltip_panel.size

	if target_pos.x + panel_size.x > viewport_size.x:
		target_pos.x = viewport_size.x - panel_size.x - 8

	if target_pos.y + panel_size.y > viewport_size.y:
		target_pos.y = viewport_size.y - panel_size.y - 8

	target_pos.x = max(8, target_pos.x)
	target_pos.y = max(8, target_pos.y)

	tooltip_panel.global_position = target_pos

func build_skill_tooltip(skill: BattleSkill) -> String:
	var lines: Array[String] = []

	lines.append(skill.name)
	lines.append("属性：%s" % skill.element)
	lines.append("类型：%s" % get_skill_category_text(skill.category))
	lines.append("威力：%d" % skill.power)
	lines.append("怒气消耗：%d" % skill.rage_cost)

	if skill.is_ultimate:
		lines.append("分类：必杀技")
	else:
		lines.append("分类：普通技能")

	lines.append("习得等级：Lv.%d" % skill.learn_level)

	if skill.learn_condition != "":
		lines.append("习得条件：%s" % skill.learn_condition)

	if skill.effect_ids.size() > 0:
		lines.append("效果编号：%s" % ", ".join(skill.effect_ids))

	if skill.description != "":
		lines.append("")
		lines.append(skill.description)

	return "\n".join(lines)
	
func get_skill_category_text(category: String) -> String:
	match category:
		"physical":
			return "物理"
		"special":
			return "特殊"
		"status":
			return "属性"
		_:
			return category

func add_log(text: String) -> void:
	battle_log.append_text(text + "\n")


func _on_back_to_map_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/map/WorldMap.tscn")
	
func _on_switch_pressed() -> void:
	add_log("换精灵功能还没有实现。")

func _on_item_pressed() -> void:
	add_log("道具功能还没有实现。")

func _on_capture_pressed() -> void:
	add_log("捕捉功能还没有实现。")

func _on_escape_pressed() -> void:
	add_log("你尝试逃跑，但当前测试战斗暂不允许逃跑。")
