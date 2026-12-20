extends Node

signal inventory_updated
signal cash_updated(value: int)

enum LOCATION {
	FLINDERS_STREET,
	SPENCER_STREET
}

const CURRENT_SAVE_VERSION: int = 1

var cash: int:
	set(value):
		cash = value
		cash_updated.emit(value)

var inventory: Dictionary[Item, int] = {
	preload("uid://2mv2kifbnyn7"): 5,
	preload("uid://yyd3xx31yv3k"): 5,
}

var story_act: int = 0
var main_story_flags: Dictionary[String, bool] = {}
var side_story_flags: Dictionary[String, bool] = {}

var unlocked_characters: Dictionary[String, MainCharacterResource] = {
	"Archita": preload("res://resources/entities/characters/Archita.tres"),
	"Minnie": preload("res://resources/entities/characters/Minnie.tres"),
	"Theo": preload("res://resources/entities/characters/Theo.tres")
}
var current_character: MainCharacterResource = unlocked_characters.get("Archita")

var synergy_attack: SynergyAttack = preload("res://resources/synergy attacks/TestSynergyAttack.tres")
var starting_buff: StatusEffect = preload("res://resources/status effects/IncreaseAttack.tres")
var chain_limit: int = 4
var arena_enemy_count: Dictionary[int, Array] = {}
var last_location: LOCATION

var seen_enemies: Array[EnemyResource]

var save_data: SaveData = SaveData.new()

func set_main_flag(flag: String, value: bool = true) -> void:
	main_story_flags.set(flag, value)

func set_side_flag(flag: String, value: bool = true) -> void:
	side_story_flags.set(flag, value)

func get_main_flag(flag: String) -> bool:
	return main_story_flags.get(flag, false)

func get_side_flag(flag: String) -> bool:
	return side_story_flags.get(flag, false)

func has_item(item_name: String) -> bool:
	for item: Item in inventory.keys():
		if item.item_name == item_name:
			return true
	return false

func store_data_to_resource() -> SaveData:
	save_data.CURRENT_SAVE_VERSION = CURRENT_SAVE_VERSION
	save_data.cash = cash
	save_data.inventory = inventory
	save_data.active_quest = QuestManager.active_quest
	save_data.active_quest_progression = QuestManager.active_quest.quest_progression
	save_data.current_quests = QuestManager.current_quests
	save_data.completed_quests = QuestManager.completed_quests
	save_data.main_story_flags = main_story_flags
	save_data.side_story_flags = side_story_flags
	save_data.story_act = story_act
	save_data.unlocked_characters = unlocked_characters
	save_data.current_character = current_character
	save_data.seen_enemies = seen_enemies
	save_data.synergy_attack = synergy_attack
	save_data.starting_buff = starting_buff
	save_data.chain_limit = chain_limit
	save_data.last_location = last_location
	save_data.timestamp = Time.get_datetime_string_from_system(false, true)
	return save_data

func load_data_from_resource(data: SaveData) -> void:
	data.CURRENT_SAVE_VERSION = CURRENT_SAVE_VERSION
	cash = data.cash
	inventory = data.inventory
	main_story_flags = data.main_story_flags
	side_story_flags = data.side_story_flags
	story_act = data.story_act
	unlocked_characters = data.unlocked_characters
	current_character = data.current_character
	synergy_attack = data.synergy_attack
	starting_buff = data.starting_buff
	chain_limit = data.chain_limit
	last_location = data.last_location
	seen_enemies = data.seen_enemies
	QuestManager.active_quest = data.active_quest
	QuestManager.active_quest.quest_progression = data.active_quest_progression
	QuestManager.current_quests = data.current_quests
	QuestManager.completed_quests = data.completed_quests
	QuestManager.completed_quests_updated.emit()
	QuestManager.current_quests_updated.emit()
