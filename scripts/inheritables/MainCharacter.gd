extends Resource
class_name MainCharacterResource

signal food_eaten(food: Item)

@export_category("Setup")
@export var character_name: String = ""
@export_color_no_alpha var albedo_color: Color
@export_file("*.tscn") var model_scene_path: String = "res://assets/models/main characters/"
@export_category("Gameplay")
@export var current_food: Item = null
@export var enemy_kill_counter: int = 0:
	set(value):
		if current_food != null:
			if value >= current_food.digestion_time:
				_food_eaten()
				enemy_kill_counter = 0
		else:
			enemy_kill_counter = value
@export_group("Stats")
@export var base_speed: float = 10.0
@export var dash_time: float = 0.25
@export var base_atk: float = 50.0
@export var base_def: float = 50.0
@export var base_hp: float = 100.0
@export_group("Combat Config")
@export var ranged_character: bool = false
@export var projectile_speed: float = 40.0
@export var special_attack: SpecialAttack
@export var attack_distance: float = 50.0
@export var knockback_strength: float = 5.0

#cpu vars
@export_category("CPU")
@export_subgroup("Back Away")
@export var back_away_distance: float = 1.0
@export var back_away_timer: float = 3.0
@export_range(0.1, 1.0, 0.1) var back_away_speed_mult: float = 0.5
@export_subgroup("Circle")
@export var circle_distance: float = 1.0
@export var base_min_circle_time: float = 1.0
@export var base_max_circle_time: float = 3.0
@export_range(0.1, 0.9) var base_attack_chance: float = 0.3
@export_subgroup("Misc")
@export var max_combo: int = 3
@export var rest_time: float = 0.2

func _food_eaten() -> void:
	food_eaten.emit(current_food)
	base_hp += current_food.hp
	base_atk += current_food.atk
	base_def += current_food.def
	base_speed += current_food.speed
	current_food = null
