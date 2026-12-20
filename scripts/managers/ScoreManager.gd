extends Node
class_name ScoreManager

@onready var arena_manager: ArenaManager = $".."
@onready var score_display: CanvasLayer = $"../ScoreDisplay"
@onready var score_stats: RichTextLabel = $"../ScoreDisplay/Control/Panel/MarginContainer/VBoxContainer/ScoreStats"

var start_time: float = 0.0
var elapsed_time: float = 0.0
var end_time: float = 0.0

var damage_taken: float = 0.0
var damage_inflicted: float = 0.0
var counters_performed: int = 0
var statuses_inflicted: int = 0
var synergy_activations: int = 0
var synergy_combos: int = 0
var synergy_multipler_activations: int = 0

var character_attacks_count: Dictionary[MainCharacterResource, int]

func _ready() -> void:
	score_display.hide()
	start_time = Time.get_ticks_msec()

func _process(delta: float) -> void:
	elapsed_time = (Time.get_ticks_msec() - start_time)

func battle_ended() -> void:
	score_display.show()
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	
	var mvp: MainCharacterResource = character_attacks_count.find_key(character_attacks_count.values().max())
	
	var ms: int = int(elapsed_time) % 1000
	var total_seconds: int = int(elapsed_time / 1000.0)
	var seconds: int = total_seconds % 60
	var minutes: int = int(total_seconds / 60.0)
	
	score_stats.text = """Damage Taken: %d
	Damage Inflicted: %d
	Counters Performed: %d
	Statuses Inflicted: %d
	Synergy Activations: %d
	Synergy Combos: %d
	Synergy Max Multiplier Activations: %d
	Most Valuable Player: %s
	
	Time Taken: %02d:%02d.%03d
	Cash Earned: %d
	Drops Earned: %s
	""" % [damage_taken, damage_inflicted, counters_performed, statuses_inflicted, synergy_activations, synergy_combos, synergy_multipler_activations, mvp.character_name, minutes, seconds, ms, arena_manager.enemy_cash, str(arena_manager.enemy_drops)]
	
func _on_leave_pressed() -> void:
	TransitionManager.load_scene(arena_manager.last_location[DataManager.last_location], TransitionManager.LOADING_SCREEN_TYPE.DEFAULT)
