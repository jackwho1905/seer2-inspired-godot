extends Control

@onready var test_battle_button: Button = $Root/TestBattleButton

func _ready() -> void:
	print("WorldMap ready")
	print("Button found: ", test_battle_button)
	test_battle_button.pressed.connect(_on_test_battle_pressed)

func _on_test_battle_pressed() -> void:
	print("测试战斗按钮被点击")
	var err := get_tree().change_scene_to_file("res://scenes/battle/BattleScene.tscn")
	print("切换场景结果: ", err)
