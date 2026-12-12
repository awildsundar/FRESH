extends Control
class_name EchoLogDisplay

@onready var enemy_list: VBoxContainer = $MarginContainer/HBoxContainer/Panel/MarginContainer/ScrollContainer/EnemyList
@onready var enemy_stats: Label = $MarginContainer/HBoxContainer/Panel2/MarginContainer/VBoxContainer/EnemyStats

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_populate_enemy_list()

func _populate_enemy_list() -> void:
	for child in enemy_list.get_children():
		child.queue_free()
	
	for enemy in DataManager.seen_enemies:
		var enemy_display: Button = Button.new()
		enemy_display.text = enemy.enemy_name
		
		enemy_display.alignment = HORIZONTAL_ALIGNMENT_LEFT
		enemy_display.add_theme_font_size_override("font_size", 50)
		enemy_list.add_child(enemy_display)
		enemy_display.mouse_entered.connect(_enemy_hovered.bind(enemy))
		enemy_display.focus_entered.connect(_enemy_hovered.bind(enemy))

func _enemy_hovered(enemy: EnemyResource) -> void:
	enemy_stats.text = """
	Drops: %s
	Drop Rate: %d
	
	Stats: %d HP, %d ATK, %d DEF, %d SPEED
	
	Description:
	%s
	""" % [enemy.drop.item_name, enemy.drop_rate, enemy.base_hp, enemy.base_atk, enemy.base_def, enemy.base_speed, enemy.enemy_description]
