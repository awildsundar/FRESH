extends FoldableContainer
class_name QuestList

@onready var display: VBoxContainer = $VBoxContainer
@onready var description: Label = $VBoxContainer/Description

var quest: Quest

func _ready() -> void:
	title = quest.quest_title
	description.text = quest.description
	
	quest.progression_changed.connect(populate_step_list)
	populate_step_list()

func populate_step_list() -> void:
	for child in display.get_children():
		child.queue_free()
	
	if quest.quest_completed == false:
		for string in quest.steps:
			var step_display: RichTextLabel = RichTextLabel.new()
			step_display.fit_content = true
			step_display.bbcode_enabled = true
			step_display.add_theme_font_size_override("normal_font_size", 30)
			if quest.quest_progression - 1 >= quest.steps.find(string):
				step_display.text = "[s]" + string + "[/s]"
			else:
				step_display.text = string
			display.add_child(step_display)
	else:
		var step_display: Label = Label.new()
		step_display.text = "Cash: %d Shards: %d" % [quest.cash, quest.shards]
		step_display.add_theme_font_size_override("font_size", 30)
		display.add_child(step_display)
