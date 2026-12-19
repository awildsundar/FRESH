extends MarginContainer
class_name ConcurrentDialogueContainer

@onready var character_label: Label = %CharacterLabel
@onready var dialogue_label: DialogueLabel = %DialogueLabel

func apply_concurrent_dialogue_line(dialogue_line: DialogueLine) -> void:
	character_label.visible = not dialogue_line.character.is_empty()
	
	var character_color: Color
	if DataManager.unlocked_characters.has(dialogue_line.character):
		character_color = DataManager.unlocked_characters.get(dialogue_line.character).albedo_color
	else:
		character_color = Color.DARK_GRAY
	
	var ch_box: StyleBoxTexture = character_label.get_theme_stylebox("normal").duplicate()
	ch_box.modulate_color = character_color
	
	character_label.add_theme_stylebox_override("normal", ch_box)

	character_label.text = tr(dialogue_line.character, "dialogue")

	dialogue_label.hide()
	dialogue_label.dialogue_line = dialogue_line

	dialogue_label.show()
	if not dialogue_line.text.is_empty():
		dialogue_label.type_out()
		await dialogue_label.finished_typing
