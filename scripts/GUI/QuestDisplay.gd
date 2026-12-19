extends MarginContainer
class_name QuestDisplay

@onready var quest_name: Label = $VBoxContainer/VBoxContainer/QuestName
@onready var quest_step: Label = $VBoxContainer/QuestStep
@onready var line_separator: HSeparator = $VBoxContainer/VBoxContainer/HSeparator
@onready var container: VBoxContainer = $VBoxContainer


func _ready() -> void:
	QuestManager.connect("quest_started", quest_started)
	QuestManager.connect("quest_updated", quest_updated)
	QuestManager.connect("quest_completed", quest_completed)
	SaveManager.connect("game_loaded", quest_loaded)
	
	if QuestManager.active_quest != null:
		quest_name.text = QuestManager.active_quest.quest_title
		quest_step.text = QuestManager.active_quest.steps[QuestManager.active_quest.quest_progression]
	else:
		quest_name.text = ""
		quest_step.text = ""
	
	var sb: StyleBoxLine = StyleBoxLine.new()
	sb.color = DataManager.current_character.albedo_color
	sb.thickness = 6
	sb.grow_end = 10
	line_separator.add_theme_stylebox_override("separator", sb)

func quest_started(quest: Quest) -> void:
	quest_name.text = quest.quest_title
	quest_step.text = quest.steps[quest.quest_progression]

func quest_loaded(_slot: int) -> void:
	var quest: Quest = QuestManager.active_quest
	quest_name.text = quest.quest_title
	quest_step.text = quest.steps[quest.quest_progression]

func quest_updated(quest: Quest) -> void:
	quest_name.text = quest.quest_title
	quest_step.text = quest.steps[quest.quest_progression]

func quest_completed(quest: Quest) -> void:
	quest_name.text = quest.quest_title
	quest_step.text = "Cash: %d \n Shards: %d" % [quest.cash, quest.shards]
	await get_tree().create_timer(1.5).timeout
	quest_name.text = ""
	quest_step.text = ""
