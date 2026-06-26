extends Control

var player: BattleCreature
var enemy: BattleCreature
var battle_finished: bool = false

@onready var player_name_label: Label = $Root/MainVBox/BattleField/PlayerSide/PlayerName
@onready var player_hp_bar: ProgressBar = $Root/MainVBox/BattleField/PlayerSide/PlayerHP
@onready var player_rage_bar: ProgressBar = $Root/MainVBox/BattleField/PlayerSide/PlayerRage
@onready var player_status_label: Label = $Root/MainVBox/BattleField/PlayerSide/PlayerStatus
@onready var player_sprite: TextureRect = $Root/MainVBox/BattleField/PlayerSide/PlayerSprite

@onready var enemy_name_label: Label = $Root/MainVBox/BattleField/EnemySide/EnemyName
@onready var enemy_hp_bar: ProgressBar = $Root/MainVBox/BattleField/EnemySide/EnemyHP
@onready var enemy_rage_bar: ProgressBar = $Root/MainVBox/BattleField/EnemySide/EnemyRage
@onready var enemy_status_label: Label = $Root/MainVBox/BattleField/EnemySide/EnemyStatus
@onready var enemy_sprite: TextureRect = $Root/MainVBox/BattleField/EnemySide/EnemySprite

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

func _ready() -> void:
	back_button.pressed.connect(_on_back_to_map_pressed)
	switch_button.pressed.connect(_on_switch_pressed)
	item_button.pressed.connect(_on_item_pressed)
	capture_button.pressed.connect(_on_capture_pressed)
	escape_button.pressed.connect(_on_escape_pressed)
	
	setup_layout()
	setup_test_battle()
	bind_skill_buttons()
	refresh_ui()

	add_log("战斗开始！")


func setup_test_battle() -> void:
	var skill_1 = BattleSkill.new("重击", "physical", 45, 0, "基础攻击。")
	var skill_2 = BattleSkill.new("藤蔓打击", "physical", 75, 15, "造成草木伤害。")
	var skill_3 = BattleSkill.new("生长", "status", 0, 20, "恢复少量体力。")
	var skill_4 = BattleSkill.new("森之怒", "special", 110, 35, "强力草木攻击。")
	var skill_5 = BattleSkill.new("森罗万象", "special", 150, 100, "消耗全部怒气的必杀技。")

	player = BattleCreature.new(
		"小叶兽",
		"草木",
		220,
		80,
		75,
		65,
		65,
		70,
		[skill_1, skill_2, skill_3, skill_4, skill_5],
		"res://assets/sprites/creatures/xiaoyeshou.png"
	)

	var e_skill_1 = BattleSkill.new("撞击", "physical", 40, 0, "基础攻击。")
	var e_skill_2 = BattleSkill.new("暗影爪", "physical", 80, 20, "暗影攻击。")

	enemy = BattleCreature.new(
		"影菇兽",
		"暗影",
		200,
		78,
		70,
		60,
		60,
		60,
		[e_skill_1, e_skill_2]
	)

	add_log("你派出了 %s！" % player.name)
	add_log("野生的 %s 出现了！" % enemy.name)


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


func enemy_turn() -> void:
	if battle_finished:
		return

	var skill: BattleSkill = enemy.skills[0]

	if enemy.rage >= 20 and enemy.skills.size() > 1:
		skill = enemy.skills[1]

	use_skill(enemy, player, skill)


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

	attacker.rage = min(100, attacker.rage + 8)
	defender.rage = min(100, defender.rage + 6)

	add_log("%s 使用了 %s，对 %s 造成 %d 点伤害。" % [
		attacker.name,
		skill.name,
		defender.name,
		damage
	])


func calc_damage(attacker: BattleCreature, defender: BattleCreature, skill: BattleSkill) -> int:
	var attack_value: int
	var defense_value: int

	if skill.category == "special":
		attack_value = attacker.sp_atk
		defense_value = defender.sp_def
	else:
		attack_value = attacker.atk
		defense_value = defender.def

	var safe_defense: int = max(1, defense_value)
	var base_damage: float = float(skill.power) * float(attack_value) / float(safe_defense)
	var random_factor: float = randf_range(0.9, 1.1)
	var final_damage: int = int(base_damage * random_factor)

	return max(1, final_damage)


func refresh_ui() -> void:
	player_name_label.text = "%s（%s）" % [player.name, player.element]
	enemy_name_label.text = "%s（%s）" % [enemy.name, enemy.element]

	player_hp_bar.max_value = player.max_hp
	player_hp_bar.value = player.hp
	player_rage_bar.max_value = 100
	player_rage_bar.value = player.rage

	enemy_hp_bar.max_value = enemy.max_hp
	enemy_hp_bar.value = enemy.hp
	enemy_rage_bar.max_value = 100
	enemy_rage_bar.value = enemy.rage

	refresh_skill_buttons()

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

	# 血条、怒气条固定尺寸
	player_hp_bar.custom_minimum_size = Vector2(240, 22)
	enemy_hp_bar.custom_minimum_size = Vector2(240, 22)

	player_rage_bar.custom_minimum_size = Vector2(220, 18)
	enemy_rage_bar.custom_minimum_size = Vector2(220, 18)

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

		if i >= player.skills.size():
			button.disabled = true
			continue

		var skill: BattleSkill = player.skills[i]
		button.text = "%s\n威力:%d 怒气:%d" % [
			skill.name,
			skill.power,
			skill.rage_cost
		]

		button.disabled = battle_finished or player.rage < skill.rage_cost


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
