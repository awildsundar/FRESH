extends Resource
class_name SaveData

@export var CURRENT_SAVE_VERSION: int = 1

@export var cash: int = 0

@export var inventory: Dictionary[Item, int] = {}

@export var story_act: int = 0
@export var main_story_flags: Dictionary[String, bool] = {}
@export var side_story_flags: Dictionary[String, bool] = {}

@export var unlocked_characters: Dictionary[String, MainCharacterResource]
@export var current_character: MainCharacterResource

@export var synergy_attack: SynergyAttack
@export var starting_buff: StatusEffect
@export var chain_limit: int = 4
@export var last_location: DataManager.LOCATION

@export var seen_enemies: Array[EnemyResource]

@export var active_quest: Quest = null
@export var active_quest_progression: int = 0
@export var current_quests: Array[Quest] = []
@export var completed_quests: Array[Quest] = []

@export var timestamp: String
