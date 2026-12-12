extends Resource
class_name EnemyResource

enum ENEMY_TYPE {
	BASIC,
	FRACTURE,
	BOSS
}

enum ENEMY_CLASS {
	DEFAULT,
	RANGED
}

@export var enemy_name: String
@export_multiline() var enemy_description: String
@export var enemy_type: ENEMY_TYPE = ENEMY_TYPE.BASIC
@export var enemy_class: ENEMY_CLASS = ENEMY_CLASS.DEFAULT
@export var drop: Item
@export_range(0.01, 1.0, 0.01) var drop_rate: float = 1.0
#gameplay vars
@export_category("Gameplay")
@export_group("Stats")
@export var base_speed: float = 10.0
@export var dash_time: float = 0.25
@export var base_atk: float = 50.0
@export var base_def: float = 50.0
@export var base_hp: float = 100.0
@export_group("Combat Config")
@export var ranged_enemy: bool = false
@export var projectile_speed: float = 40.0
@export var status_effect: StatusEffect
@export var attack_distance: float = 50.0
@export var knockback_strength: float = 5.0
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
@export_subgroup("Misc")
@export var cash: int = 10
